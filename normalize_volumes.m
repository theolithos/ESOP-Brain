% Copyright (C) 2026 Jakob Rosén
% SPDX-License-Identifier: GPL-3.0-or-later

function normalize_volumes(volume_csv_file, icv_csv_file, normalized_volume_csv_file)
%NORMALIZE_VOLUMES Divide every regional volume by intracranial volume.

volume_table = readtable(volume_csv_file,'VariableNamingRule','preserve');
icv_table = readtable(icv_csv_file,'VariableNamingRule','preserve');

% Rows in the two files must refer to the same images in the same order.
assert(isequal(string(volume_table{:,1}),string(icv_table{:,1})), ...
    'Volume and ICV filenames or row order do not match.');

regional_volumes = volume_table{:,2:end};
intracranial_volume = icv_table{:,2};
normalized_volumes = regional_volumes./intracranial_volume;

normalized_table = volume_table;
normalized_table{:,2:end} = normalized_volumes;
writetable(normalized_table,normalized_volume_csv_file);

end
