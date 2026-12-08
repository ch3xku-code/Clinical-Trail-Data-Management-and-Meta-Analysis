
title "Clinical Trial Data Quality Assessment";

/* 1. Create a working copy */

data work.clean_data;
    set work.raw_data;
run;


/* 2. Check missing values */

proc means data=work.clean_data
    n nmiss;
    var N_Total Recurrent_Stroke Major_Bleeding;
    title "Missing Value Assessment";
run;

/* 3. Check duplicate study-treatment records */

proc sql;
    create table work.duplicate_check as
    select Study,
           Treatment,
           count(*) as Duplicate_Count
    from work.clean_data
    group by Study, Treatment
    having calculated Duplicate_Count > 1;
quit;

title "Duplicate Record Assessment";

proc print data=work.duplicate_check;
run;


/* 4. Validate numerical ranges */

data work.clean_data;
    set work.clean_data;

    length Data_Quality_Status $10;

    if missing(Study) or missing(Treatment)
       or missing(N_Total)
       or missing(Recurrent_Stroke)
       or missing(Major_Bleeding)
       then Data_Quality_Status = "REVIEW";

    else if N_Total <= 0
       or Recurrent_Stroke < 0
       or Major_Bleeding < 0
       or Recurrent_Stroke > N_Total
       or Major_Bleeding > N_Total
       then Data_Quality_Status = "REVIEW";

    else if Treatment not in ("DAPT","Aspirin")
       then Data_Quality_Status = "REVIEW";

    else Data_Quality_Status = "PASS";
run;


/* 5. Calculate clinical event rates */

data work.clean_data;
    set work.clean_data;

    if N_Total > 0 then do;

        Stroke_Rate =
        (Recurrent_Stroke / N_Total) * 100;

        Bleeding_Rate =
        (Major_Bleeding / N_Total) * 100;

    end;

    label Stroke_Rate =
    "Recurrent Stroke Rate (%)";

    label Bleeding_Rate =
    "Major Bleeding Rate (%)";

    format Stroke_Rate Bleeding_Rate 8.2;
run;


/* 6. Display cleaned dataset */

proc print data=work.clean_data label;
    title "Cleaned Clinical Trial Dataset";
run;


/* 7. Quality status summary */

proc freq data=work.clean_data;
    tables Data_Quality_Status / missing;
    title "Data Quality Summary";
run;


/* 8. Final dataset structure */

proc contents data=work.clean_data;
    title "Final Clean Dataset Structure";
run;

title;