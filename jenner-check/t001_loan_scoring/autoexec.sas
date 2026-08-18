/* cap input rows for the captured run */
options obs=100;

/* jobexec.sas normally opens a CAS session against a SAS Viya server
   (cas mysess; caslib _all_ assign;) and reads/writes CAS tables under
   the "public" and "casuser" caslibs. Jenner runs base SAS, so this
   bundle drops the CAS session bootstrap and works with a local WORK
   copy of the same HMEQ (Home Equity) columns the script scores
   against. The scoring logic, the outcome-labeling DATA step, the
   PROC PRINT, and every PROC SGPLOT call below are copied unmodified
   from the upstream script. */

/* small HMEQ-shaped sample standing in for public.hmeq (the historical
   loan book jobexec.sas compares the applicant against); columns and
   roles match the &dm_interval_input / &dm_binary_input / &dm_nominal_input
   macros defined in this repo's jobexec_forest_train.sas */
data hmeq;
  length REASON $10 JOB $10;
  input LOAN MORTDUE VALUE YOJ REASON $ JOB $ BAD;
  datalines;
1100 25860 39025 10.5 HomeImp Other  1
1300 70053 68400 7    HomeImp Other  1
1500 13500 16700 4    HomeImp Other  0
1700 97800 112000 3   HomeImp Office 0
1800 30548 40320 9    HomeImp Other  0
1800 48649 57037 5.5  HomeImp Mgr    0
2000 64536 79916 7    HomeImp Office 0
2000 84768 108347 3   HomeImp Office 0
2000 92851 128248 12  HomeImp Office 0
2300 91500 105000 4   Other   Other  0
2400 13976 16204 5    DebtCon Sales  1
2500 26000 33500 6    HomeImp Self   1
;
run;
