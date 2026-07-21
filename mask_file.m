% Copyright (C) 2026 Jakob Rosén
% SPDX-License-Identifier: GPL-3.0-or-later

function masked_image=mask_file(label_map_file,tissue_map_file,masked_file,masktab)
%MASK_FILE Retain the permitted tissue classes within each anatomical region.
%
% MAPER tissue classes are encoded as:
%   0 = background, 1 = CSF, 2 = gray matter, 3 = white matter
% Each row of masktab specifies which of these four classes should be
% retained for the corresponding anatomical label.

tissue_image = load_untouch_nii(tissue_map_file);
label_image = load_untouch_nii(label_map_file);
assert(isequal(size(tissue_image.img),size(label_image.img)), ...
    'Label map and tissue-class map dimensions do not match.');

masked_labels = zeros(size(label_image.img),'like',label_image.img);

for region=1:size(masktab,1)
    permitted_tissue_classes = find(masktab(region,:)==1)-1;
    keep_voxels = label_image.img==region & ...
        ismember(tissue_image.img,permitted_tissue_classes);
    masked_labels(keep_voxels) = region;
end

masked_image = label_image;
masked_image.img = masked_labels;
save_untouch_nii(masked_image,masked_file);

end
