function [alignedImgGray, alignedImgRGB] = preprocessImages(images)
    
    % B/W, Contrast, Brightness
    [grayImages, matchedImgContrast] = preprocessToGrayscale(images);
    colorImages = preprocessToColor(images);
    numImages = length(images);

    %%-------------------------------------------------------------------------
    % Cutting Border, Handling Google Logo
    
    % cropRatio = 0.06; %percentage 
    % matchedImgContrast = cropImageBorders(matchedImgContrast, cropRatio);
    % grayImages = cropImageBorders(grayImages, cropRatio);


    %%-------------------------------------------------------------------------
    % Feature Detection, Matching & Alignment
    firstImgRef = 0;
    
    if firstImgRef == 1
    % for first Image being the reference
        refImg = matchedImgContrast{1};
        alignedImgGray = cell(1, numImages);
        alignedImgGray{1} = refImg; % reference is already aligned
        alignedImgRGB{1} = colorImages{1};

        
        for i = 2:numImages
            [alignedImgGray{i}, tforms{i}, alignedImgRGB{i}, matchDisplay{i}] = transformToReference(refImg, matchedImgContrast{i}, images{i});
        end
    else
        % for sequential matching/ previous Image being reference
        alignedImgGray = cell(1, numImages);
        tforms = cell(1, numImages);
        
        alignedImgGray{1} = matchedImgContrast{1};
        alignedImgRGB{1} = colorImages{1};
        tforms{1} = projective2d(eye(3)); % no transformation needed for first Image
        
        % Align each image to the previous one
        for i = 2:numImages
            refImg = alignedImgGray{i-1};          % previous aligned image
            currImg = matchedImgContrast{i};           % current image
            currImgRGB = colorImages{i};
        
            [alignedImgGray{i}, tforms{i}, alignedImgRGB{i}] = transformToReference(refImg, currImg, currImgRGB);
        end
    end

end