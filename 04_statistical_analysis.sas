/*========================================================
PROJECT: DAPT vs Aspirin Meta-Analysis
STEP 4: STATISTICAL ANALYSIS
========================================================*/

/* Check that cleaned data is available */

proc print data=work.clean_data;
    title "Input Data for Statistical Analysis";
run;


/*========================================================
1. MACRO FOR RISK RATIO AND 95% CI
========================================================*/

%macro rr_analysis(event=, output=, outcome=);

proc sql;
    create table work.temp_rr as
    select
        a.Study,
        a.N_Total as N_DAPT,
        a.&event as E_DAPT,
        b.N_Total as N_Aspirin,
        b.&event as E_Aspirin
    from work.clean_data as a
    inner join work.clean_data as b
    on a.Study=b.Study
    where a.Treatment="DAPT"
      and b.Treatment="Aspirin";
quit;


/* Calculate Risk Ratio */

data work.&output;
    set work.temp_rr;

    /* Continuity correction for zero events */

    if E_DAPT=0 or E_Aspirin=0 then do;
        A=E_DAPT+0.5;
        B=N_DAPT-E_DAPT+0.5;
        C=E_Aspirin+0.5;
        D=N_Aspirin-E_Aspirin+0.5;

        N1=N_DAPT+1;
        N0=N_Aspirin+1;
    end;

    else do;
        A=E_DAPT;
        B=N_DAPT-E_DAPT;
        C=E_Aspirin;
        D=N_Aspirin-E_Aspirin;

        N1=N_DAPT;
        N0=N_Aspirin;
    end;

    Risk_DAPT=A/N1;
    Risk_Aspirin=C/N0;

    Risk_Ratio=Risk_DAPT/Risk_Aspirin;

    Log_RR=log(Risk_Ratio);

    SE=sqrt((1/A)-(1/N1)+(1/C)-(1/N0));

    Lower_CI=exp(Log_RR-(1.96*SE));
    Upper_CI=exp(Log_RR+(1.96*SE));

    Weight=1/(SE**2);

    format Risk_DAPT Risk_Aspirin percent8.2;
    format Risk_Ratio Lower_CI Upper_CI 8.3;

    label Risk_Ratio="Risk Ratio"
          Lower_CI="Lower 95% CI"
          Upper_CI="Upper 95% CI";

run;


/* Display results */

title "&outcome - Risk Ratio Analysis";

proc print data=work.&output label;
run;


/* Fixed-effect inverse-variance pooled estimate */

proc sql;
    create table work.pooled_&output as
    select
        sum(Weight*Log_RR)/sum(Weight) as Pooled_Log_RR,
        sqrt(1/sum(Weight)) as Pooled_SE
    from work.&output;
quit;

data work.pooled_&output;
    set work.pooled_&output;

    Pooled_RR=exp(Pooled_Log_RR);

    Lower_CI=exp(Pooled_Log_RR-(1.96*Pooled_SE));
    Upper_CI=exp(Pooled_Log_RR+(1.96*Pooled_SE));

    format Pooled_RR Lower_CI Upper_CI 8.3;

    label Pooled_RR="Pooled Risk Ratio"
          Lower_CI="Lower 95% CI"
          Upper_CI="Upper 95% CI";
run;

title "&outcome - Pooled Fixed Effect Estimate";

proc print data=work.pooled_&output label;
run;

%mend rr_analysis;


/*========================================================
2. RECURRENT STROKE ANALYSIS
========================================================*/

%rr_analysis(
    event=Recurrent_Stroke,
    output=stroke_rr,
    outcome=Recurrent Stroke
);


/*========================================================
3. MAJOR BLEEDING ANALYSIS
========================================================*/

%rr_analysis(
    event=Major_Bleeding,
    output=bleeding_rr,
    outcome=Major Bleeding
);


/*========================================================
4. FOREST PLOT - RECURRENT STROKE
========================================================*/

ods graphics on;

title "Forest Plot - Recurrent Stroke";

proc sgplot data=work.stroke_rr;

    highlow y=Study
            low=Lower_CI
            high=Upper_CI;

    scatter x=Risk_Ratio y=Study;

    refline 1 / axis=x
        lineattrs=(pattern=shortdash);

    xaxis type=log
          label="Risk Ratio (95% Confidence Interval)";

    yaxis label="Clinical Trials";

run;


/*========================================================
5. FOREST PLOT - MAJOR BLEEDING
========================================================*/

title "Forest Plot - Major Bleeding";

proc sgplot data=work.bleeding_rr;

    highlow y=Study
            low=Lower_CI
            high=Upper_CI;

    scatter x=Risk_Ratio y=Study;

    refline 1 / axis=x
        lineattrs=(pattern=shortdash);

    xaxis type=log
          label="Risk Ratio (95% Confidence Interval)";

    yaxis label="Clinical Trials";

run;

ods graphics off;

title;