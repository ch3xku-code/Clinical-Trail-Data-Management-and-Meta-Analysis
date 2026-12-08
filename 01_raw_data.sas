/*==================================================
PROJECT: DAPT vs Aspirin Meta-Analysis
STEP 1: RAW CLINICAL TRIAL DATA
==================================================*/

data work.raw_data;

length Study $10 Treatment $10;

input Study $
      Treatment $
      N_Total
      Recurrent_Stroke
      Major_Bleeding;

datalines;
FASTER DAPT 198 14 5
FASTER Aspirin 194 21 0
CHANCE DAPT 2584 212 7
CHANCE Aspirin 2586 303 8
POINT DAPT 2432 116 23
POINT Aspirin 2449 156 10
THALES DAPT 5523 284 36
THALES Aspirin 5493 347 11
;

run;

/* Display raw dataset */

proc print data=work.raw_data;
    title "Raw Clinical Trial Data";
run;

/* Check dataset structure */

proc contents data=work.raw_data;
run;