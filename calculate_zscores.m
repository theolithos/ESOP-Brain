% Copyright (C) 2026 Jakob Rosén
% SPDX-License-Identifier: GPL-3.0-or-later

function zscores=calculate_zscores(normalized_volume_csv_file, ...
    ref_normalized_volume_csv_file,zscore_csv_file)
%CALCULATE_ZSCORES Express patient volumes relative to the reference cohort.
%
% For each anatomical region:
%   z = (normalized patient volume - reference mean) / reference SD

patient_table = readtable(normalized_volume_csv_file, ...
    'VariableNamingRule','preserve');
reference_table = readtable(ref_normalized_volume_csv_file, ...
    'VariableNamingRule','preserve');

assert(isequal(string(patient_table.Properties.VariableNames(2:end)), ...
               string(reference_table.Properties.VariableNames(2:end))), ...
    'Patient and reference regional headers do not match.');

patient_volumes = patient_table{:,2:end};
reference_volumes = reference_table{:,2:end};

reference_mean = mean(reference_volumes,1);
reference_sd = std(reference_volumes,0,1);
zscores = (patient_volumes-reference_mean)./reference_sd;

zscore_table = patient_table;
zscore_table{:,2:end} = zscores;
writetable(zscore_table,zscore_csv_file);

end
