% Copyright (C) 2026 Jakob Rosén
% SPDX-License-Identifier: GPL-3.0-or-later

function mask_dir(seg120_dir,tc3crisp_dir,masked_dir,custom_mask_file)
%MASK_DIR Apply tissue-class masks to all MAPER label maps in a directory.
%
% custom_mask_file is tab-delimited and contains one row for each region:
%   column 1 (Code): segment number
%   column 2 (Region): segment name
%   columns 3-6: BG, CSF, GM, and WM
% A value of 1 retains that tissue class; an empty value excludes it.

mask_table = readtable(custom_mask_file,'Delimiter','\t', ...
    'VariableNamingRule','preserve');
assert(isequal(mask_table.Code,(1:120)'), ...
    'Segment codes in custom_mask.csv must run from 1 to 120.');

% Read the four tissue-class columns. Empty cells are interpreted as 0.
masktab = mask_table{:,{'BG','CSF','GM','WM'}};
masktab(isnan(masktab)) = 0;
assert(isequal(size(masktab),[120 4]) && all(ismember(masktab(:),[0 1])), ...
    'The BG, CSF, GM, and WM columns must contain only 1 or empty values.');

label_maps = dir(fullfile(seg120_dir,'*.nii.gz'));
if ~exist(masked_dir,'dir')
    mkdir(masked_dir);
end

for i=1:numel(label_maps)
    filename = label_maps(i).name;
    fprintf('Masking %s\n',filename);

    label_map_file = fullfile(seg120_dir,filename);
    tissue_map_file = fullfile(tc3crisp_dir,filename);
    masked_file = fullfile(masked_dir,filename);

    mask_file(label_map_file,tissue_map_file,masked_file,masktab);
end

end
