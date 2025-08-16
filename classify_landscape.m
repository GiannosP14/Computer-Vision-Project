function [heatmapsMasked, changeRates] = classify_landscape(preprocessed_images,mode, targetClassName)
    numFrames = length(preprocessed_images);

    if mode == "difference"
        highlightedImg = cell(2, 1);
        targetMasks = cell(2, 1);

        % highlight the requested class in the first and last image
        [highlightedImg{1}, targetMasks{1}] = classify_single_landscape_highlight(preprocessed_images{1}, targetClassName);
        [highlightedImg{2}, targetMasks{2}] = classify_single_landscape_highlight(preprocessed_images{numFrames}, targetClassName);

        % heatmap of change
        [heatmapsMasked,changeRates]  = landscape_heatmap(highlightedImg, "difference", targetMasks );

        
    elseif mode == "timelapse of changes"
        highlightedImg = cell(numFrames, 1);
        targetMasks = cell(numFrames, 1);

        % highlight the requested class in all images
        for i = 1:length(preprocessed_images)
            [highlightedImg{i} , targetMasks{i}]= classify_single_landscape_highlight(preprocessed_images{i}, targetClassName);
        end
        % heatmaps of changes
        [heatmapsMasked,changeRates]  = landscape_heatmap(highlightedImg,"timelapse", targetMasks );


    elseif mode == "timelapse" 
        highlightedImg = cell(numFrames, 1);
        targetMasks = cell(numFrames, 1);

        % highlight the requested class in all images
        for i = 1:length(preprocessed_images)
            [highlightedImg{i} , targetMasks{i}]= classify_single_landscape_highlight(preprocessed_images{i}, targetClassName);
        end

        % only return the highlighted images and masks, no change heatmap
        heatmapsMasked = highlightedImg;
        changeRates = targetMasks;
    else 
        error("Invalid mode. Use 'difference', 'timelapse of changes' or 'timelapse'.");
    end