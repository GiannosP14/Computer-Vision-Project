function [overlayImage, targetMask] = classify_single_landscape_highlight(img, targetClassName)
    % INPUT:
    %   img             : H×W×3 RGB image
    %   targetClassName : string, one of 'Water', 'Glacier', 'Vegetation', 'Urban', 'Barren Land'
    % OUTPUT:
    %   overlayImage : RGB image with only the selected class highlighted
    %   targetMask   : Binary mask of the selected class
    img = im2double(img);

    % Define class labels
    classLabels = ["Water","Glacier","Vegetation","Urban","Barren Land"];
 
    % Higlight all classes in red
    classColors = [  1  0 0 ;
                     1  0 0;
                    1  0 0;
                    1  0 0;
                    1  0 0;];

    % Ensure valid input class
    targetIdx = find(classLabels == targetClassName, 1);
    if isempty(targetIdx)
        error("Invalid targetClassName. Choose from: " + join(classLabels, ", "));
    end

    % Generate all semantic masks 
    R = img(:,:,1); G = img(:,:,2); B = img(:,:,3);
    sumRGB = R + G + B;
    brightEnough = sumRGB > 0.15;
    fracG = zeros(size(G)); fracB = zeros(size(B)); fracR = zeros(size(R));

    fracG(brightEnough) = G(brightEnough) ./ sumRGB(brightEnough);
    fracB(brightEnough) = B(brightEnough) ./ sumRGB(brightEnough);
    fracR(brightEnough) = R(brightEnough) ./ sumRGB(brightEnough);

    L = 0.299*R + 0.587*G + 0.114*B;

    grayImg = rgb2gray(img);
    hsvImage = rgb2hsv(img);

    localStd = stdfilt(grayImg, true(3));
    localEntropy = entropyfilt(grayImg, true(3));
    isSmooth = localStd < 0.04 & localEntropy < 4;
    isVerySmooth = localStd < 0.01 & localEntropy < 2.0;

    H = hsvImage(:,:,1); % Hue
    S = hsvImage(:,:,2); % Saturation
    V = hsvImage(:,:,3); % Brightness
    isBright     = V > 0.6;
    isLowSat     = S < 0.4;
    isNotBlue    = ~(H > 0.5 & H < 0.7); % ~180–250° hue = glacier tones

    strongUrbanMask = (max(max(R, G), B) - min(min(R, G), B) < 0.15 & L > 0.3) & ~isVerySmooth;
    
    % glacier mask for low saturation high brightness regions
    glacierMask = ((L > 0.7 & (max(max(R, G), B) - min(min(R, G), B)) < 0.25) | ...     
              (L > 0.65 & sumRGB > 1.8 & (max(max(R, G), B) - min(min(R, G), B)) < 0.3) | ... 
              (L > 0.75 & sumRGB > 1.9) | ...                                       
              (sumRGB > 2.0 & (max(max(R, G), B) - min(min(R, G), B)) < 0.3));... 
    
    % water mask for blue tones and for turquoise-like colors if smooth
    waterMask1 = (fracB > 0.5 & L < 0.65);                            % Moderate blue and brightness
    waterMask2 = (fracB > fracG * 1.2 & fracB > fracR * 1.7 & L < 0.65);  % Blue dominance over green and red
    waterMask3 = (abs(fracB - fracG) < 0.3 & fracB > 0.35 & fracG > 0.3 & fracR < 0.25 & L < 0.65); % Turquoise-like, low red
    waterMask4 = (fracB > 0.30 & fracR < 0.25 & L < 0.7);             % Blue strong, very low red
    waterMask = waterMask1 | waterMask2 | waterMask3 | waterMask4;
    waterMask = waterMask & ~strongUrbanMask & isVerySmooth & (sumRGB > 0.15);

    % vegetation mask for green tones excluding water and glacier
    vegetationMask = ((fracG > 0.9*fracR & fracG > 1.0*fracB & L<0.30) | ...
                      (fracG > 1.1*fracR & fracG > 1.2*fracB & L>0.30)) & ...
                      ~waterMask & ~glacierMask ;
    
    % barren land mask for bright, low saturation, not blue, smooth areas
    barrenMask = glacierMask & isBright & isLowSat & isNotBlue & isSmooth; 

    % urban mask for bright, low saturation, not blue, smooth areas
    urbanMask = ~waterMask & ~glacierMask & ~vegetationMask & ~barrenMask & isLowSat & ~isVerySmooth;

    % Remove very dark pixels from all masks
    veryDark = L < 0.1; 
    if any(veryDark(:))
        urbanMask(veryDark) = false;
        vegetationMask(veryDark) = false;
        waterMask(veryDark) = false;
        glacierMask(veryDark) = false;
        barrenMask(veryDark) = false;
    end

    % Stack masks
    allMasks = cat(3, waterMask, glacierMask, vegetationMask, urbanMask, barrenMask);

    % Create target mask and overlay
    targetMask = allMasks(:,:,targetIdx);

    % Create overlay image to highlight the target class
    overlayColor = reshape(classColors(targetIdx,:), 1, 1, 3);
    overlayImage = img;

    alpha = 0.6;  % Overlay strength
    for c = 1:3
        channel = overlayImage(:,:,c);
        channel(targetMask) = (1-alpha)*channel(targetMask) + alpha*overlayColor(:,:,c);
        overlayImage(:,:,c) = channel;
    end


end
