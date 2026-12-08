/*==================================================
PROJECT: DAPT vs Aspirin Meta-Analysis
STEP 2: DESCRIPTIVE STATISTICAL ANALYSIS
==================================================*/

title "Descriptive Analysis of Clinical Trial Data";

/* 1. Dataset structure */

proc contents data=work.raw_data;
run;

/* 2. Overall summary statistics */

proc means data=work.raw_data
    n mean std min max sum;
    var N_Total Recurrent_Stroke Major_Bleeding;
run;

/* 3. Treatment-wise summary */

proc means data=work.raw_data
    n mean std min max;
    class Treatment;
    var N_Total Recurrent_Stroke Major_Bleeding;
run;

/* 4. Study-wise summary */

proc means data=work.raw_data
    n mean std min max;
    class Study;
    var N_Total Recurrent_Stroke Major_Bleeding;
run;

/* 5. Frequency distribution */

proc freq data=work.raw_data;
    tables Study Treatment;
run;

title;