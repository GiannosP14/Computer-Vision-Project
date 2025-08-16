
function months = get_month_index(filename)
    filename = char(filename);  % handle cell input

    % Use fileparts to clean extension
    [~, name, ~] = fileparts(filename);

    % Match two number groups separated by underscore
    tokens = regexp(name, '^(\d{1,4})_(\d{1,4})$', 'tokens');

    if isempty(tokens)
        error("Filename must contain two numbers separated by underscore, e.g. 'YYYY_MM' or 'MM_YYYY'. Got: '%s'", filename);
    end

    nums = str2double(tokens{1});
    if numel(nums) < 2
        error("Unable to extract both year and month from filename: '%s'", filename);
    end

    a = nums(1);
    b = nums(2);

    % Determine which is year and which is month
    if a >= 1000 && b >= 1 && b <= 12
        year = a;
        month = b;
    elseif b >= 1000 && a >= 1 && a <= 12
        year = b;
        month = a;
    else
        error("Could not interpret '%s' as Year_Month or Month_Year; got [%d %d]", name, a, b);
    end

    months = year * 12 + month;
end
