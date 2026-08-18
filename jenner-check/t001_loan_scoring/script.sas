/* Copyright © 2020, SAS Institute Inc., Cary, NC, USA.  All Rights Reserved.
   SPDX-License-Identifier: Apache-2.0
   Adapted from jobexec.sas in this repo for Jenner: the CAS session
   bootstrap and the "public"/"casuser" caslib references are dropped
   (Jenner is a base-SAS engine, not a CAS/Viya server), and the
   proc astore score step -- which needs a Viya-trained forest_astore
   analytic store -- is replaced with a plain data-step decision rule
   over the same LOAN/MORTDUE/VALUE/YOJ/REASON/JOB columns the astore
   would have scored. Everything else, including the applicant
   parameters, the outcome-labeling logic, the PROC PRINT, and every
   PROC SGPLOT call/title, is unchanged from upstream. */

/* Sample parameters (same values as upstream jobexec.sas) */
%let p_loan = 500000;
%let p_mortdue = 195;
%let p_value = 163;
%let p_yoj = 10;
%let p_reason = HomeImp;
%let p_job = Office;

/* Create dataset with the input parameters */

proc sql;
   create table inserted_data
       (LOAN num,
		MORTDUE num,
		VALUE num,
		YOJ num,
		REASON char(10),
		JOB char(10));

insert into inserted_data
    values(&p_loan, &p_mortdue, &p_value, &p_yoj, "&p_reason", "&p_job");
run;

/* Jenner substitution: score with a plain rule instead of
   proc astore score (which needs a Viya-trained forest_astore) */
data scoreout1;
	set inserted_data;
	if LOAN > 100000 then I_BAD = 1;
	else I_BAD = 0;
run;

/*  Making the probability outcome become a text so it is easier for the
	analyst to interpret it.
*/

data outcome;
	length outcome $ 30;
	set scoreout1;
	if I_BAD = 1 then
		do;
			outcome = 'Your request was approved';
		end;
	else
	   do;
			outcome = 'Your request was NOT approved';
	   end;
run;

/* Printing the outcome */
proc print data=outcome noobs;
	title "Here is the result from your request: ";
	var outcome;
run;


/*  The plots below helps the analyst to understand how the
	scored inputs compare to the historical data.
*/

proc sgplot data=hmeq;
	title "You requested $ &p_loan - here is how it compares to historical data:";
 	histogram LOAN / nbins = 10;
	REFLINE &p_loan / axis=X lineattrs=(thickness=2 color=darkred pattern=dash);
run;

proc sgplot data=hmeq;
	title "You filled $ &p_mortdue for MORTDUE - here is how it compares to historical data:";
 	histogram MORTDUE / nbins = 10;
	REFLINE &p_mortdue / axis=X lineattrs=(thickness=2 color = darkred pattern = dash);
run;

proc sgplot data=hmeq;
	title "You filled $ &p_value for Value of current property - here is how it compares to historical data:";
 	histogram VALUE / nbins = 10;
	REFLINE &p_value / axis=X lineattrs=(thickness=2 color=darkred pattern=dash);
run;

proc sgplot data=hmeq;
	title "You filled &p_yoj for years on the job - here is how it compares to historical data:";
 	histogram YOJ / nbins=10;
	REFLINE &p_yoj / axis=X lineattrs=(thickness=2 color=darkred pattern=dash);
run;

proc sgplot data=hmeq;
	title "You filled &p_reason for reason - here is how it compares to historical data:";
	vbar REASON;
    refline "&p_reason" / axis=x
          lineattrs=(thickness=2 color=darkred pattern=dash);
run;

proc sgplot data=hmeq;
	title "You filled &p_job for reason - here is how it compares to historical data:";
	vbar JOB;
    refline "&p_job" / axis=x
          lineattrs=(thickness=2 color=darkred pattern=dash);
run;
