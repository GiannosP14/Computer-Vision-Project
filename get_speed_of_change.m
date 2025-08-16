function [changeOutput] = get_speed_of_change(preprocessed_images, image_filenames, mode)
    numImages = numel(preprocessed_images);

    % failsafe for 1 image
    if numImages < 2
        changeOutput = preprocessed_images{1};
    end

    % time indexing (in months since 0 AD)
    timeIndices = zeros(numImages, 1);
    for i = 1:numImages
        timeIndices(i) = get_month_index(image_filenames{i});
    end

    % convert images to double RGB stack
    [rows, cols, ~] = size(preprocessed_images{1});
    imageStack = zeros(rows, cols, 3, numImages);
    for i = 1:numImages
        imageStack(:,:,:,i) = im2double(preprocessed_images{i});
    end

    % compute overlap mask: where all channels > 0 in all images
    validMask = true(rows, cols);
    for i = 1:numImages
        img = imageStack(:,:,:,i);
        validMask = validMask & all(img > 0, 3);  % per-pixel RGB validity
    end

    % process according to mode
    switch mode
        case "difference"
            dt = timeIndices(end) - timeIndices(1);
            if dt == 0
                warning("Same image");
                changeOutput = zeros(rows, cols);
            end

            img1 = imageStack(:,:,:,1);
            imgN = imageStack(:,:,:,end);

            % Per-pixel Euclidean distance in RGB
            diffRGB = sqrt(sum((imgN - img1).^2, 3)) ;
            
            % exclude small differences
            diffRGB(diffRGB < 0.8*mean(diffRGB)) = 0;

            speedMap = diffRGB / dt;
            speedMap(~validMask) = 0;

            % Min-mean normalization
            validChanges = speedMap(validMask);
            minVal = min(validChanges);
            meanVal = mean(validChanges);
            
            if meanVal == minVal
                warning("No detectable change. Returning zero map.");
                changeOutput = zeros(rows, cols);
            else
                % Normalize the speed map (value - min) / (mean - min)
                speedMap = (speedMap - minVal) / (meanVal - minVal);
                speedMap(speedMap < 0) = 0;
                changeOutput = speedMap;
            end

        case "timelapse"
            changeOutput = cell(numImages - 1, 1);
            for i = 1:numImages-1
                dt = timeIndices(i+1) - timeIndices(i); % time delta between images
                if dt == 0
                    warning("Zero time delta between image %d and %d", i, i+1);
                    changeOutput{i} = zeros(rows, cols);
                    continue;
                end
                
                imgA = imageStack(:,:,:,i);
                imgB = imageStack(:,:,:,i+1);

                % Per-pixel RGB distance
                diffRGB = sqrt(sum((imgB - imgA).^2, 3));
                diffRGB(diffRGB < 0.8*mean(diffRGB)) = 0;
                speedMap = diffRGB / dt;

                % Valid only where both images are non-black in all channels
                pairMask = all(imgA > 0, 3) & all(imgB > 0, 3);
                speedMap(~pairMask) = 0;

                % Min-mean normalization
                validChanges = speedMap(pairMask);
                minVal = min(validChanges);
                meanVal = mean(validChanges);
                
                if meanVal == minVal
                    warning("No detectable change between image %d and %d. Returning zero map.", i, i+1);
                    changeOutput{i} = zeros(rows, cols);
                    continue;
                end

                % Normalize: (value - min) / (mean - min) to mitigate the high speed differences due to varying time intervals (1month vs 1 year)
                speedMap = (speedMap - minVal) / (meanVal - minVal);
                speedMap(speedMap < 0) = 0;


                changeOutput{i} = speedMap;
            end
            
            % Normalize all change maps to the same range for more accurate visualization
            minChange = min(cellfun(@(x) min(x(:)), changeOutput));
            maxChange = max(cellfun(@(x) max(x(:)), changeOutput));

            for i = 1:numImages-1
                changeOutput{i} = (changeOutput{i} - minChange) / (maxChange - minChange);
                changeOutput{i}(changeOutput{i} < 0) = 0;  % Ensure no negative values
            end

        otherwise
            error("Invalid mode. Use 'difference' or 'timelapse'.");
    end
end
