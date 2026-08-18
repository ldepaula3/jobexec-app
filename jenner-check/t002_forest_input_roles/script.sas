/* Copyright © 2020, SAS Institute Inc., Cary, NC, USA.  All Rights Reserved.
   SPDX-License-Identifier: Apache-2.0
   Adapted from jobexec_forest_train.sas in this repo for Jenner.

   jobexec_forest_train.sas defines a set of "data mining" role macros
   (%dm_interval_input, %dm_binary_input, %dm_nominal_input, ...) that
   list which HMEQ columns feed the model and in what role, then hands
   that variable list straight to a CAS-only proc forest run:

       input %dm_interval_input / level=interval;
       input %dm_binary_input %dm_nominal_input %dm_ordinal_input %dm_unary_input / level=nominal;

   proc forest is a CAS action and has no base-SAS equivalent Jenner
   can run, so this bundle keeps the four role macros verbatim (byte
   for byte from upstream, including the 'name'n literals) and calls
   them from PROC MEANS / PROC FREQ instead -- the same variable list,
   in the same interval-vs-class roles the macros encode, run through
   base-SAS descriptive statistics against the BAD target. */

%macro dm_unary_input;
%mend dm_unary_input;
%global dm_num_unary_input;
%let dm_num_unary_input = 0;
%macro dm_interval_input;
   'LOAN'n 'MORTDUE'n 'VALUE'n 'YOJ'n
%mend dm_interval_input;
%global dm_num_interval_input;
%let dm_num_interval_input = 7 ;
%macro dm_binary_input;
   'REASON'n
%mend dm_binary_input;
%global dm_num_binary_input;
%let dm_num_binary_input = 1 ;
%macro dm_nominal_input;
	'JOB'n
%mend dm_nominal_input;
%global dm_num_nominal_input;
%let dm_num_nominal_input = 4 ;
%macro dm_class_input;
	'REASON'n
%mend dm_class_input;
%global dm_num_class_input;
%let dm_num_class_input = 5 ;

/* Jenner substitution for "proc forest ... input %dm_interval_input / level=interval;":
   descriptive stats over the same interval inputs, split by the binary
   input role (REASON), as a base-SAS stand-in for the CAS-only forest fit. */
proc means data=hmeq n mean std min max;
  var %dm_interval_input;
  class %dm_binary_input;
  title "Interval inputs (dm_interval_input) by binary input (dm_binary_input)";
run;

/* Jenner substitution for "input %dm_binary_input %dm_nominal_input ... / level=nominal;":
   cross-tab the nominal input (JOB) against the target (BAD), the same
   nominal-role variable proc forest would have consumed. */
proc freq data=hmeq;
  tables %dm_nominal_input * BAD / nocol norow;
  title "Nominal input (dm_nominal_input) vs. target BAD";
run;
