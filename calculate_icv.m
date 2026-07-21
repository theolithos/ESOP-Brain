% Copyright (C) 2026 Jakob Rosén
% SPDX-License-Identifier: GPL-3.0-or-later

function calculate_icv(icv_dir,icv_csv_file)
%CALCULATE_ICV Calculate intracranial volume from binary MAPER masks.

mask_files = dir(fullfile(icv_dir,'*.nii.gz'));
filenames = {mask_files.name}';
intracranial_volumes = zeros(numel(mask_files),1);

for i=1:numel(mask_files)
    filename = mask_files(i).name;
    fprintf('Calculating ICV for %s\n',filename);

    mask = load_untouch_nii(fullfile(icv_dir,filename));
    voxel_volume = prod(mask.hdr.dime.pixdim(2:4));
    intracranial_voxels = nnz(mask.img==1);
    intracranial_volumes(i) = intracranial_voxels*voxel_volume;
end

output = table(filenames,intracranial_volumes, ...
    'VariableNames',{'Filename','ICV'});
writetable(output,icv_csv_file);

end
