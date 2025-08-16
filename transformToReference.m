function [alignedImgGray, tform, alignedRGB, matchDisplay] = transformToReference(refImage, currImgGray, currImgRGB)
%TRANSFORMTOREFERENCE Aligns currImgGray to refImage using feature-based projective transform.
%   Uses KAZE features and estgeotform2d with error handling and validation.

    % Detect KAZE features (robust for natural scenes)
    refPoints = detectKAZEFeatures(cropImageBorders(refImage, 0.06), 'Threshold', 0.003);
    currPoints = detectKAZEFeatures(cropImageBorders(currImgGray, 0.06), 'Threshold', 0.003);

    % Select strongest N points
    % N = 300;
    % refPoints = refPoints.selectStrongest(N);
    % currPoints = currPoints.selectStrongest(N);

    % Extract features
    [refFeatures, refValid] = extractFeatures(refImage, refPoints);
    [currFeatures, currValid] = extractFeatures(currImgGray, currPoints);

    % Match features
    indexPairs = matchFeatures(refFeatures, currFeatures, ...
        'MaxRatio', 0.8, 'MatchThreshold', 30, 'Unique', true);

    % Check for minimum number of matches
    if size(indexPairs, 1) < 4
        warning('Too few matches found (<4). Returning original image.');
        tform = projective2d(eye(3));
        alignedImgGray = currImgGray;
        alignedRGB = currImgRGB;
        return;
    end

    % Get matched point coordinates
    matchedRef  = refValid(indexPairs(:,1)).Location;
    matchedCurr = currValid(indexPairs(:,2)).Location;

    figHandle = figure('Visible', 'off');
    showMatchedFeatures(refImage, currImgGray, matchedRef, matchedCurr);
    matchDisplay = figHandle;

    % Estimate projective transformation
    try
        [tform, inlierIdx] = estgeotform2d( ...
            matchedCurr, matchedRef, ...
            'affine', ...
            MaxNumTrials=30000, ...
            MaxDistance=4, ...
            Confidence=99.5);

        % Validate transformation matrix
        if rcond(tform.A) < 1e-7 || any(~isfinite(tform.A), 'all')
            warning('Transformation matrix is nearly singular or invalid. Returning original image.');
            tform = projective2d(eye(3));
            alignedImgGray = currImgGray;
            alignedRGB = currImgRGB;
            return;
        end

        % Warp image
        try
            % outputView = imref2d(size(refImage));
            outputStyle = affineOutputView(size(refImage),tform,"BoundsStyle","SameAsInput");
            alignedImgGray = imwarp(currImgGray, tform, 'OutputView', outputStyle);

            if nargin >= 3 && ~isempty(currImgRGB)
                alignedRGB = imwarp(currImgRGB, tform, 'OutputView', outputStyle);
            end
        catch
            warning('imwarp failed. Returning original image.');
            tform = projective2d(eye(3));
            alignedImgGray = currImgGray;
            alignedRGB = currImgRGB;
        end

    catch ME
        warning(['Transformation estimation failed: ', ME.message]);
        tform = projective2d(eye(3));
        alignedImgGray = currImgGray;
        alignedRGB = currImgRGB;
    end
end
