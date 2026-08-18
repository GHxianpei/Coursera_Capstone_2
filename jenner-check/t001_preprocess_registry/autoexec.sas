/* cap input rows for the captured run */
options obs=100;

/* The original script reads DTA_IN.&registry_input. and writes to DTA_PRE.*
   via LIBNAMEs that point at CIHI-supplied folders on the user's own system.
   Point both at WORK sub-libraries so the bundle is self-contained. */
libname dta_in  "%sysfunc(pathname(work))";
libname dta_pre "%sysfunc(pathname(work))";

%let registry_input = registry;

/* Synthetic registry sample - no real individual data. Rows are constructed
   to exercise every branch of the original validation logic:
     - two clean, valid records (one alive, one deceased after DOB)
     - a missing-DOB exception (person_id=104)
     - an invalid-gender exception (person_id=105, gender "X")
     - a date-of-death-before-DOB exception (person_id=106)
     - a duplicate PERSON_ID (person_id=107 appears twice) */
data dta_in.registry;
  length province_code $2 person_id 8 reg_gender_code $1 reg_postal_code $6
         hcn_valid_2015_indicator $1 hcn_valid_2016_indicator $1;
  format reg_dob reg_date_of_death date9.;
  input province_code $ person_id reg_dob :date9. reg_gender_code $
        reg_date_of_death :date9. reg_postal_code $
        hcn_valid_2015_indicator $ hcn_valid_2016_indicator $;
  datalines;
ON 101 15MAR1955 M . K1A0B1 Y Y
ON 102 22JUL1972 F 03FEB2020 M4B1B3 Y Y
ON 103 09NOV1988 F . L5B4C3 Y N
ON 104 . M . K2P1L4 Y Y
ON 105 14JUN1960 X . N2J3Z4 Y Y
ON 106 01JAN2000 M 15DEC1999 T2P1J9 Y Y
ON 107 05MAY1975 F . V6B2Z9 Y Y
ON 107 05MAY1975 F . V6B2Z9 Y Y
;
run;
