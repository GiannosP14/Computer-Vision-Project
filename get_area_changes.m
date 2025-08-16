function [highlightedImg, changeRates] = get_area_changes(preprocessed_images, mode)
    numFrames = length(preprocessed_images);

    if mode == "difference"
        % Compare first and last image for area changes
        [highlightedImg,changeRates] = compute_difference_heatmap(preprocessed_images{1}, preprocessed_images{numFrames});
        
    elseif mode == "timelapse"
        % Compute per-frame differences wrt first image and highlight changes
        highlightedImg = cell(numFrames - 1, 1);
        changeRates = zeros(numFrames - 1, 1);

        numImages = numel(preprocessed_images);

        for i = 2:numImages
            [highlightedImg{i},changeRates(i)] = compute_difference_heatmap(preprocessed_images{1}, preprocessed_images{i});
        end

    elseif mode == "brightness_change"
        % Compute brightness change overlay (higlight darkening and brightening)
        highlightedImg = brightness_difference(preprocessed_images{1}, preprocessed_images{numFrames});
        changeRates = 0;
    else
        error("Invalid mode. Use 'difference' or 'timelapse' or 'brightness_change'.");
    end
end


function [outImg, changeRate] = compute_difference_heatmap(img1,img2)

    refImg = im2double(img1);
    newImg = im2double(img2);

    validImg = sum(newImg, 3) > 0.05;
    overlapMask = validImg;
    
    % Grayscale difference
    diff = abs(refImg - newImg);
    if size(diff, 3) == 3
        diff = mean(diff, 3);
    end

    threshold = 0.5; 
    % Change rate
    diffValues = diff(overlapMask);
    if isempty(diffValues)
        changeRate = NaN;
    else
        % ignore small changes
        changeMask = diffValues > threshold;
        changeRate = sum(changeMask) / numel(overlapMask);
    end

    % Heatmap
    outImg = NaN(size(diff));
    outImg(overlapMask) = diff(overlapMask);
end


function overlayImg = brightness_difference(img1, img2)
    % Compute brightness differences
    brightness1 = mean(img1, 3);
    brightness2 = mean(img2, 3);

    % Determine valid overlap region (nonzero in both images)
    validMask = (brightness1 > 0) & (brightness2 > 0);

    % Compute difference only in overlapping region
    diff = brightness2 - brightness1;
    diff(~validMask) = 0;

    % Adaptive threshold
    threshold = quantile(abs(diff(:)), 0.85);

    % Change masks
    added = diff > threshold;
    removed = diff < -threshold;

    % Apply validMask 
    added = added & validMask;
    removed = removed & validMask;

    % Overlay on top of last image
    overlayImg = im2double(img2);


    % Overlay red where increase
    overlayImg(:,:,1) = overlayImg(:,:,1) + 0.5 * added;
    overlayImg(:,:,2) = overlayImg(:,:,2) .* ~added;
    overlayImg(:,:,3) = overlayImg(:,:,3) .* ~added;
    
    % Overlay vlue where decrease
    overlayImg(:,:,1) = overlayImg(:,:,1) .* ~removed;
    overlayImg(:,:,2) = overlayImg(:,:,2) .* ~removed;
    overlayImg(:,:,3) = overlayImg(:,:,3) + 0.5 * removed;

    % Clip to [0,1]
    overlayImg = min(max(overlayImg,0),1);

end
