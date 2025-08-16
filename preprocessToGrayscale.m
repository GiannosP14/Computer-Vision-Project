function [grayImages, matchedImages] = preprocessToGrayscale(images)
%PREPROCESSTOGRAYSCALE Converts input images to grayscale and matches contrast/brightness.
%
% Inputs:
%   images         - cell array of RGB or grayscale images
%
% Outputs:
%   grayImages     - cell array of grayscale images
%   matchedImages  - cell array of histogram-matched grayscale images

    numImages = numel(images);
    grayImages = cell(1, numImages);

    % Convert to grayscale if needed
    for i = 1:numImages
        img = images{i};
        if size(img, 3) == 3
            grayImages{i} = rgb2gray(img);
        else
            grayImages{i} = img;
        end
    end

    % Histogram match to the first image
    refImage = grayImages{1};
    refImage = histeq(refImage);
    matchedImages = cell(1, numImages);
    for i = 1:numImages
        otherIm = histeq(grayImages{i});
        matchedImages{i} = imhistmatch(otherIm, refImage);
    end
end
