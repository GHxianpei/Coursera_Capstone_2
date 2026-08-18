/* cap input rows for the captured run */
options obs=100;

/* The original script reads DTA_PRE.reg_valid (output of preprocess_01) and
   DTA_IN.&DIAGNOSIS_INPUT, writing back to DTA_PRE.*. Point both LIBNAMEs at
   WORK sub-libraries so the bundle is self-contained. */
libname dta_in  "%sysfunc(pathname(work))";
libname dta_pre "%sysfunc(pathname(work))";

%let diagnosis_input = diagnosis;

/* Synthetic "already-validated registry" sample - shaped like the output of
   pop_10_preprocess_01_registry.sas (see ../t001_preprocess_registry). No real
   individual data. Includes one person (108) with no diagnosis records, to
   exercise the "registry only" branch. */
data dta_pre.reg_valid;
  length province_code $2 person_id 8 reg_gender_code $1;
  format reg_dob reg_date_of_death date9.;
  input province_code $ person_id reg_dob :date9. reg_gender_code $ reg_date_of_death :date9.;
  datalines;
ON 101 15MAR1955 M .
ON 102 22JUL1972 F 03FEB2020
ON 103 09NOV1988 F .
ON 108 27AUG1990 F .
;
run;

/* Synthetic diagnosis sample. person_id=101 and 102 appear in the registry
   (exercise "on both files"); person_id=109 does not (exercises "diagnosis
   file only"); person_id=108 in the registry gets no diagnosis row at all
   (exercises "registry file only"). */
data dta_in.diagnosis;
  length province_code $2 person_id 8 pop_data_source_code $4
         physician_id $8 data_source_id $8 diag_classification_code $2 diag_code $6;
  format service_date date9.;
  input province_code $ person_id service_date :date9. pop_data_source_code $
        physician_id $ data_source_id $ diag_classification_code $ diag_code $;
  datalines;
ON 101 05JAN2021 DAD  PHY001 DS01 09 J449
ON 101 12MAR2021 NACR PHY002 DS02 10 E119
ON 102 20FEB2021 DAD  PHY003 DS01 09 I10
ON 109 01APR2021 DAD  PHY004 DS01 09 M545
;
run;
