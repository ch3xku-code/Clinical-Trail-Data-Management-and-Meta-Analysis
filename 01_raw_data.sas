/*====================================================
PROJECT: Clinical Trial Data Management and Meta-Analysis
TOPIC: Dual Antiplatelet Therapy vs Aspirin in Stroke
SOURCE: Bhatia et al., Stroke, 2021
====================================================*/

/* STEP 1: CREATE RAW DATASET */

data work.raw_data;

    length Study $10 Treatment $10;

    input Study $ Treatment $ N_Total
          Recurrent_Stroke Major_Bleeding;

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

/* STEP 2: DISPLAY RAW DATA */

proc print data=work.raw_data;
    title "Raw Clinical Trial Data";
run;

/* STEP 3: CHECK DATASET STRUCTURE */

proc contents data=work.raw_data;
    title "Raw Data Structure";
run;

/* STEP 4: CHECK MISSING VALUES */

proc means data=work.raw_data n nmiss;
    var N_Total Recurrent_Stroke Major_Bleeding;
    title "Missing Value Check";
run;