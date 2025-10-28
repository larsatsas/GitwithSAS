/* Common macros across the steps */
%let home_folder = /srv/nfs/kubedata/compute-landingzone/home/norlsk;
%put &home_folder.;

libname Lend "&home_folder./data";
libname LendFMT "&home_folder./formats";
options FMTSEARCH=(LendFMT);

*************************************************;
**                                             **;
**   STEP 1: LOAD THE INPUT DATA               **;
**                                             **;
*************************************************;
********************************************************************************;
** Assign Macro Variables for the libref, input csv file, and SAS data set    **;
********************************************************************************;
%let WBDataLib  = Lend;                * libref for workbench data             *;
%let inputData  = LCLoanData;          * input table                           *;
