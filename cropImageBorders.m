function maskedImages = maskImageBorders(images, cropRatio)
%MASKIMAGEBORDERS Masks (blacks out) border regions of image(s) by a given ratio.
%
% Inputs:
%   images     - single image (matrix) or cell array of images
%   cropRatio  - fraction (0–0.5) to mask from each border (e.g. 0.05 = 5%)
%
% Output:
%   maskedImages - image or cell array with black borders (same size as input)

    if isnumeric(images) || islogical(images)
        % Single image input
        maskedImages = maskSingleImage(images, cropRatio);
    elseif iscell(images)
        % Cell array of images
        numImages = numel(images);
        maskedImages = cell(1, numImages);
        for i = 1:numImages
            maskedImages{i} = maskSingleImage(images{i}, cropRatio);
        end
    else
        error('Input must be a single image matrix or a cell array of images.');
    end
end

function imgMasked = maskSingleImage(img, cropRatio)
    [h, w, c] = size(img);

    % Compute border pixel ranges
    top    = 1 : round(cropRatio * h);
    bottom = (h - round(cropRatio * h) + 1) : h;
    left   = 1 : round(cropRatio * w);
    right  = (w - round(cropRatio * w) + 1) : w;

    % Create a copy
    imgMasked = img;

    % Mask top and bottom rows
    imgMasked(top,:,:) = 0;
    imgMasked(bottom,:,:) = 0;

    % Mask left and right columns
    imgMasked(:,left,:) = 0;
    imgMasked(:,right,:) = 0;
end
