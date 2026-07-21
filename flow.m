% Copyright (C) 2026 Jakob Rosén
% SPDX-License-Identifier: GPL-3.0-or-later

%% ESOP-Brain analysis example
% This script illustrates the principal MATLAB steps used in the article.
% It is not a ready-to-run pipeline: paths, filenames, patient ordering,
% and cohort definitions must be adapted to the data being analyzed.

%% Input and output paths for the patient cohort
SEG120_DIR = 'unmasked';             % MAPER anatomical label maps
TC3CRISP_DIR = 'tc3crisp';           % MAPER tissue-class maps
ICV_DIR = 'pincram';                 % MAPER intracranial masks
MASKED_DIR = 'masked';               % Output: masked label maps
CUSTOM_MASK_FILE = 'custom_mask.csv';

ICV_CSV_FILE = 'icv.csv';
VOLUME_CSV_FILE = 'volumes.csv';
NORMALIZED_VOLUME_CSV_FILE = 'normalized_volumes.csv';
ZSCORE_CSV_FILE = 'zscores.csv';

%% Segment the patient images and calculate normalized regional volumes
% custom_mask.csv specifies which tissue classes are retained for each
% anatomical region. See mask_dir.m and the README for its format.
mask_dir(SEG120_DIR, TC3CRISP_DIR, MASKED_DIR, CUSTOM_MASK_FILE);
calculate_icv(ICV_DIR, ICV_CSV_FILE);
calculate_volumes(MASKED_DIR, CUSTOM_MASK_FILE, VOLUME_CSV_FILE);
normalize_volumes(VOLUME_CSV_FILE, ICV_CSV_FILE, ...
    NORMALIZED_VOLUME_CSV_FILE);

%% Process the reference cohort in the same way
REF_SEG120_DIR = 'ref_unmasked';
REF_TC3CRISP_DIR = 'ref_tc3crisp';
REF_ICV_DIR = 'ref_pincram';
REF_MASKED_DIR = 'ref_masked';

REF_ICV_CSV_FILE = 'ref_icv.csv';
REF_VOLUME_CSV_FILE = 'ref_volumes.csv';
REF_NORMALIZED_VOLUME_CSV_FILE = 'ref_normalized_volumes.csv';

mask_dir(REF_SEG120_DIR, REF_TC3CRISP_DIR, REF_MASKED_DIR, ...
    CUSTOM_MASK_FILE);
calculate_icv(REF_ICV_DIR, REF_ICV_CSV_FILE);
calculate_volumes(REF_MASKED_DIR, CUSTOM_MASK_FILE, REF_VOLUME_CSV_FILE);
normalize_volumes(REF_VOLUME_CSV_FILE, REF_ICV_CSV_FILE, ...
    REF_NORMALIZED_VOLUME_CSV_FILE);

%% Calculate regional z-scores
% For every region:
%   z = (normalized patient volume - reference mean) / reference SD
zscores = calculate_zscores(NORMALIZED_VOLUME_CSV_FILE, ...
    REF_NORMALIZED_VOLUME_CSV_FILE, ZSCORE_CSV_FILE);

%% Select the anatomical regions included in the statistical analysis
% The prerelease atlas contains 120 segments. Segments 100 and 101 are
% generated remainder regions representing central cerebral white matter,
% rather than expert-delineated anatomical regions. They were therefore
% excluded from the article's analysis, leaving 118 regions.
EXCLUDED_REGION_INDICES = [100 101];
zscores(:,EXCLUDED_REGION_INDICES) = [];
assert(size(zscores,2)==118, ...
    'The statistical analysis should contain 118 anatomical regions.');

%% Divide the study cohort by center
% The following row ranges are specific to the article's cohort of 95
% patients. They assume that rows are ordered by center as Gothenburg,
% Lund, Uppsala, and Prague.
assert(size(zscores,1)==95, ...
    'This study-specific example expects 95 patient rows.');

gothenburg = zscores(1:17,:);
lund       = zscores(18:42,:);
uppsala    = zscores(43:52,:);
prague     = zscores(53:95,:);

%% Divide each center by epilepsy side
% Within every center, right-sided patients precede left-sided patients.
gothenburg_right = gothenburg(1:8,:);
gothenburg_left  = gothenburg(9:17,:);

lund_right = lund(1:12,:);
lund_left  = lund(13:25,:);

uppsala_right = uppsala(1:6,:);
uppsala_left  = uppsala(7:10,:);

prague_right = prague(1:25,:);
prague_left  = prague(26:43,:);

right_sided = [gothenburg_right; lund_right; uppsala_right; prague_right];
left_sided  = [gothenburg_left;  lund_left;  uppsala_left;  prague_left];

% Mean regional profiles can now be calculated or visualized, for example:
mean_right_sided_zscores = mean(right_sided,1);
mean_left_sided_zscores = mean(left_sided,1);

%% Compare mean regional z-score profiles across centers
% Each row of center_mean_zscores represents one anatomical region and
% each column represents one epilepsy center.
center_mean_zscores = [mean(gothenburg,1)' ...
                       mean(lund,1)' ...
                       mean(uppsala,1)' ...
                       mean(prague,1)'];

% Pearson correlations and corresponding P-values between all center pairs.
[center_correlations, center_pvalues] = corr(center_mean_zscores, ...
    'Type','Pearson');

% Smallest of the six unique pairwise correlations.
upper_triangle = triu(true(4),1);
minimum_center_correlation = min(center_correlations(upper_triangle));

%% Calculate ICC(2,k)
% f_ICC expects observations in rows (regions) and raters in columns
% (centers). In f_ICC output, results{5} contains ICC(2,k).
results = f_ICC(center_mean_zscores,0.05);
icc2k = results{5}.est;
