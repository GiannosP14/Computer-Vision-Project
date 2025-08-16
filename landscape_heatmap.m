function [heatmapsMasked,changeRates] = landscape_heatmap(imageList,mode, target_masks)
    % Shows a timelapse of change heatmaps (vs. image 1)
    % INPUT:
    %   imageList       : cell array of RGB images
    %   targetClassName : string, e.g., 'Glacier', 'Urban', ...
    %
    % OUTPUT:
    %   changeRates    : array of % change per image
    %   maskedDisplays : cell array of full-frame RGB heatmaps
    
    n = length(imageList);


    if strcmp(mode, 'difference')

        refImg = im2double(imageList{1});
        targetMask =target_masks{1};
        new_image_mask = target_masks{2}; % DOUBLE CHECK THIS
        img = im2double(imageList{2});
        validImg = sum(img, 3) > 0.05;
        overlapMask = (targetMask|new_image_mask) & validImg;
        
        % Grayscale difference
        diff = abs(refImg - img);
        if size(diff, 3) == 3
            diff = mean(diff, 3);
        end
    
        % Change rate
        diffValues = diff(overlapMask);

        numel(diffValues) 
        nnz(validImg)
        if numel(diffValues) < 0.05*nnz(validImg)
            changeRates = 0;
        else
            changeMask = diffValues > 0.1;
            changeRates = sum(changeMask) / numel(diffValues);
        end
    
    
        % Heatmap
        heatmapsMasked = NaN(size(diff));
        heatmapsMasked(overlapMask) = diff(overlapMask);
    
    else % TIMELAPSE

        % Initialize
        changeRates = zeros(1, n-1);
        heatmapsMasked = cell(n, 1);
    
        refImg = im2double(imageList{1});
    
        % Get mask from reference image
        targetMask =target_masks{1};
        for i = 2:n
            new_image_mask = target_masks{i};
        
            img = im2double(imageList{i});
            validImg = sum(img, 3) > eps;
            overlapMask = (targetMask|new_image_mask) & validImg;
        
            % Grayscale difference
            diff = abs(refImg - img);
            if size(diff, 3) == 3
                diff = mean(diff, 3);
            end
        
            % Change rate
            diffValues = diff(overlapMask);
           if numel(diffValues) < 0.05*nnz(validImg)
                changeRate = 0;
            else
                changeMask = diffValues > 0.1;
                changeRate = sum(changeMask) / numel(diffValues);
            end
            changeRates(i-1) = changeRate;
        
            % Heatmap
            heatmapMasked = NaN(size(diff));
            heatmapMasked(overlapMask) = diff(overlapMask);
            heatmapsMasked{i} = heatmapMasked;
        
        end
    end
end