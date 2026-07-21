# ESOP-Brain MATLAB analysis example

This repository contains illustrative MATLAB code documenting the principal
image-processing and statistical-analysis steps used in the article
*Structural signature of temporal lobe epilepsy: a multicenter whole-brain
volumetric study*.

File paths, filenames, patient ordering, cohort definitions, and other
study-specific settings must be adapted to the data being analyzed.
Individual-level imaging and clinical data from the study are not included.

## Analysis overview

The example follows these steps:

1. MAPER supplies an anatomical label map, a tissue-class map, and an
   intracranial mask for each T1-weighted MRI scan.
2. `mask_dir.m` and `mask_file.m` retain the permitted tissue classes within
   each anatomical region, according to `custom_mask.csv`.
3. `calculate_volumes.m` uses the segment numbers and names in
   `custom_mask.csv` to calculate regional volumes in mm³.
4. `calculate_icv.m` calculates total intracranial volume.
5. `normalize_volumes.m` divides each regional volume by intracranial volume.
6. `calculate_zscores.m` expresses each normalized patient volume relative to
   the mean and standard deviation of the corresponding normalized volume in
   the IXI reference cohort.
7. `flow.m` demonstrates the study-specific cohort divisions, Pearson
   correlations between center-level mean regional z-score profiles, and
   ICC(2,k).

The regional z-score calculation is:

```text
z = (normalized patient volume - reference mean) / reference standard deviation
```

## Required inputs

The example expects matching NIfTI filenames across the following directories:

- MAPER anatomical label maps (`seg120`)
- MAPER tissue-class maps (`tc3crisp`)
- MAPER binary intracranial masks (`pincram`)

`custom_mask.csv` is a tab-delimited file containing one row for each of the
120 MAPER labels. The first column (`Code`) contains the segment number and the
second (`Region`) contains the segment name. The remaining columns specify
whether background (`BG`), cerebrospinal fluid (`CSF`), gray matter (`GM`),
and white matter (`WM`) are retained. A value of 1 means that the tissue class
is retained; an empty cell means that it is excluded.

For each anatomical label, `mask_file.m` reads the permitted tissue classes
from this table. Voxels belonging to both the anatomical label and one of its
permitted tissue classes retain their label; all other voxels are set to zero.
This produces the masked label map used for regional volume calculation.

The included `custom_mask.csv` documents the tissue-class selection used for
regional segmentation in the study.

## Study-specific definitions

The row ranges in `flow.m` reproduce the organization of the study cohort:

- Gothenburg: 17 patients
- Lund: 25 patients
- Uppsala: 10 patients
- Prague: 43 patients

Within each center, the example assumes that right-sided patients precede
left-sided patients. Researchers applying the code to other data must replace
these definitions.

The prerelease atlas contains 120 segments. Segments 100 and 101 are generated
remainder regions representing central cerebral white matter that does not
naturally belong to one of the expert-delineated anatomical regions. These two
segments are excluded in `flow.m`, leaving the 118 well-defined regions used
in the article's statistical analysis.

## MATLAB dependencies

- MATLAB
- Tools for NIfTI and ANALYZE image (`load_untouch_nii` and
  `save_untouch_nii`)
- Statistics and Machine Learning Toolbox (`corr`)
- `f_ICC` for calculation of ICC(2,k)

The relevant third-party software should be installed separately and cited in
accordance with its own documentation and license.

## Privacy

Do not commit clinical images or generated CSV files containing identifiable
or non-pseudonymized filenames. The included `.gitignore` excludes the common
image and generated-output formats used by this example.

## License

The MATLAB source code is licensed under the GNU General Public License,
version 3 or later. See `LICENSE`.
