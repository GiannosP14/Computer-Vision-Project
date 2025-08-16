function [alignedImg, tform, matchDisplay] = manualImageAlignment(refImg, targetImg, cameraParams)
% MANUALIMAGEALIGNMENT Allows manual selection of matching points between two images.
% Returns the aligned target image, transformation, and match visualization.
%
% Inputs:
%   refImg     - grayscale or RGB reference image
%   targetImg  - grayscale or RGB image to align
%   cameraParams - optional cameraParameters object for undistortion (can be omitted)
%
% Outputs:
%   alignedImg - targetImg warped to refImg
%   tform      - estimated projective2d transformation
%   matchDisplay - figure handle with matched points

    % Check if cameraParams was provided
    if nargin < 3
        cameraParams = [];
    end

    % Undistort if camera parameters are provided
    if ~isempty(cameraParams)
        refImg = undistortImage(refImg, cameraParams);
        targetImg = undistortImage(targetImg, cameraParams);
    end

    % Convert to grayscale if necessary
    if size(refImg, 3) == 3
        refGray = rgb2gray(refImg);
    else
        refGray = refImg;
    end
    if size(targetImg, 3) == 3
        targetGray = rgb2gray(targetImg);
    else
        targetGray = targetImg;
    end

    % Select matching points
    fprintf('Select at least 4 matching points. Double-click when done.\n');
    [matchedRef, matchedTarget] = cpselect(targetGray, refGray, 'Wait', true);

    if size(matchedRef, 1) < 4 || size(matchedTarget, 1) < 4
        error('At least 4 matching points are required.');
    end

    % Estimate projective transformation
    try
        [tform, inlierIdx, ~] = estgeotform2d(matchedRef, matchedTarget, ...
            'projective', ...
            MaxNumTrials=5000, MaxDistance=2, Confidence=99.9);
    catch
        warning('Projective estimation failed. Returning identity transform.');
        tform = projective2d(eye(3));
        alignedImg = targetImg;
        matchDisplay = [];
        return;
    end

    % Warp target image to reference view
    outputRef = imref2d(size(refGray));
    alignedImg = imwarp(targetImg, tform, 'OutputView', outputRef);

    % Show matched points
    matchDisplay = figure('Name', 'Manual Matched Points', Visible='off');
    showMatchedFeatures(refGray, targetGray, matchedTarget(inlierIdx,:), matchedRef(inlierIdx,:), 'montage');
    title('Inlier Matches from Manual Selection');
end
