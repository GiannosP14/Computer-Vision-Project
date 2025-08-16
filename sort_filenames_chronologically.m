function sortedFilenames = sort_filenames_chronologically(filenames)
    % Compute month indices for each filename using cellfun
    monthIndices = cellfun(@get_month_index, filenames);

    % Sort by chronological order
    [~, sortOrder] = sort(monthIndices);
    sortedFilenames = filenames(sortOrder);
end
