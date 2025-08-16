function matchedImages = preprocessToColor(images)
%PREPROCESSTOCOLOR Histogram matches color images to first image, channel-wise,
% adjusting only pixels overlapping in all images.
%
% Inputs:
%   images         - cell array of RGB images (uint8 or double)
%
% Outputs:
%   matchedImages  - cell array of matched RGB images (double)

    numImages = numel(images);
    matchedImages = cell(1, numImages);

    % Convert all images to double [0 1]
    imgStack = cellfun(@(x) im2double(x), images, 'UniformOutput', false);

    % Build overlap mask: pixels valid (non-black) in all images (based on grayscale)
    [h, w, ~] = size(imgStack{1});
    validCounts = zeros(h, w);
    for i = 1:numImages
        gray = rgb2gray(imgStack{i});
        validCounts = validCounts + (gray > 0.02);
    end
    overlapMask = validCounts == numImages;

    % Reference image channels
    refImg = imgStack{1};

    for i = 1:numImages
        img = imgStack{i};
        matchedImg = zeros(h, w, 3);

        for ch = 1:3
            % Extract channel data
            channelData = img(:,:,ch);
            refChannel = refImg(:,:,ch);

            % Histogram match only on overlapping pixels
            matchedChannel = channelData;  % initialize

            % Use overlapping pixels only for matching
            matchedChannel(overlapMask) = imhistmatch(channelData(overlapMask), refChannel(overlapMask));

            % Keep original outside overlap
            matchedImg(:,:,ch) = matchedChannel;
        end

        % Clamp values to [0,1]
        matchedImg = min(max(matchedImg, 0), 1);

        matchedImages{i} = matchedImg;
    end
end
