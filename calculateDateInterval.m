function intervalMonths = calculateDateInterval(fileNames)
% fileNames: cell array of strings with date patterns in filenames
% Supports formats like '6_2023', '06_2023', '2023_6', '2023_06'

    if ischar(fileNames)
        fileNames = cellstr(fileNames);
    end

    numFiles = numel(fileNames);
    dates = datetime([], [], []);

    for i = 1:numFiles
        name = fileNames{i};
        tokens = regexp(name, '(\d{1,4})_(\d{1,4})', 'tokens');
        if isempty(tokens)
            warning('No date pattern found in "%s". Skipping.', name);
            continue;
        end
        parts = str2double(tokens{1});
        if parts(1) > 1900
            yearVal = parts(1);
            monthVal = parts(2);
        else
            monthVal = parts(1);
            yearVal = parts(2);
        end
        try
            dates(end+1) = datetime(yearVal, monthVal, 1); %#ok<AGROW>
        catch
            warning('Invalid date in "%s". Skipping.', name);
        end
    end

    % Compute interval in months
    if isempty(dates)
        intervalMonths = NaN;
        warning('No valid dates found.');
    else
        minDate = min(dates);
        maxDate = max(dates);
        intervalMonths = (year(maxDate) - year(minDate)) * 12 + ...
                         (month(maxDate) - month(minDate));
    end
end
