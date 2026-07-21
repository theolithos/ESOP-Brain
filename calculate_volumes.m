% Copyright (C) 2026 Jakob Rosén
% SPDX-License-Identifier: GPL-3.0-or-later

function calculate_volumes(masked_dir,custom_mask_file,volume_csv_file)
%CALCULATE_VOLUMES Calculate the volume of each masked anatomical region.

region_table = readtable(custom_mask_file,'Delimiter','\t', ...
    'VariableNamingRule','preserve');
region_numbers = region_table.Code;
region_names = region_table.Region;
number_of_regions = height(region_table);

image_files = dir(fullfile(masked_dir,'*.nii.gz'));
filenames = {image_files.name}';
regional_volumes = zeros(numel(image_files),number_of_regions);

for i=1:numel(image_files)
    filename = image_files(i).name;
    fprintf('Calculating regional volumes for %s\n',filename);

    image = load_untouch_nii(fullfile(masked_dir,filename));
    voxel_volume = prod(image.hdr.dime.pixdim(2:4));

    for region=1:number_of_regions
        regional_voxels = nnz(image.img==region_numbers(region));
        regional_volumes(i,region) = regional_voxels*voxel_volume;
    end
end

% Write filenames, regional names, and volumes to a CSV file.
output = cell(numel(image_files)+1,number_of_regions+1);
output{1,1} = 'Filename';
output(1,2:end) = cellstr(string(region_names))';
output(2:end,1) = filenames;
output(2:end,2:end) = num2cell(regional_volumes);
writecell(output,volume_csv_file);

end
