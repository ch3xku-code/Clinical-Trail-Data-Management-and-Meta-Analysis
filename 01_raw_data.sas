/*=======
PROJECT
Clinical Trail Data Management and Meta-Analysis

Topic:
Dual Antiplatelet Therapy vs Aspirin in Stroke

Source:
Bhatia et al., Stroke, 2021

Purpose:
1. Enter published clinical-trail data
2. Validate data
3. Clean data
4. Create analysis variables
5.Perform statistical analysis
==============

/*----------

data raw_data;

length study $10
treatment $10;

input study $
treatment $
n_total
recurrent_stroke
major_bleeding;

datalines;

/* Published trail data will be entered here */;
run;

proc print data=raw_data;
	title "Raw Clinical Trail Data";
run;