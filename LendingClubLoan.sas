****************************************************************************************;
**                                                                                    **;
**         WORKBENCH WORKSHOP: Building AI Using SAS and Python                       **;
**                                                                                    **;
****************************************************************************************;
**                                                                                    **;
**  Lending Club is a peer-to-peer Lending company based in the US. They connect      **;
**  people looking to invest money with people who want to borrow money. When         **;
**  investors invest their money through Lending Club, this money is passed on        **;
**  to borrowers, and when borrowers pay back their loans, the capital plus the       **;
**  interest passes back to the investors. It is a win for everyone because the       **;
**  borrowers usually get lower loan rates and the investors receive higher returns.  **;
**                                                                                    **;
**  Our goal today is to develop a model that predicts whether the borrower will      **;
**  pay back the loan. We have historical data that contains one row per borrower.    **;
**  Our target variable is DEFAULT (0/1). Default represents whether the borrower     **;
**  defaulted(1) on the loan or paid(0) it back in full.                              **;
**                                                                                    **;
**  We will step though a standard model development process:                         **;
**      STEP 1: LOAD the input file                                                   **;
**      STEP 2: EXPLORE the data                                                      **;    
**      STEP 3: PARTITION the data                                                    **;
**      STEP 4: TRAIN a model                                                         **;
**      STEP 5: EVALUATE the results                                                  **;
**      STEP 6: SCORE the hold out sample                                             **;
**                                                                                    **;
****************************************************************************************;

*****************************************************;
**  system options                                 **;
*****************************************************;
* options source source2 mprint mlogic symbolgen;
* options nosource nosource2 nomprint nomlogic nosymbolgen;
ods graphics on;

*****************************************************;
**  assign librefs and identify the format library **;
*****************************************************;
libname Lend '/home/sasdemo/data';
run;
libname LendFMT '/home/sasdemo/formats';
run;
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
%let inputFile  = %str('/home/sasdemo/data/LENDINGCLUBLOANDATA.csv');
********************************************************************************;
** Pull the .csv file into a SAS data set                                     **;
********************************************************************************;
data &WBDataLib..&inputData.;
  %let _EFIERR_ = 0; /* set the ERROR detection macro variable */
  infile &inputFile. delimiter = ',' MISSOVER DSD firstobs=2 ;
      format CreditPolicy Default PublicRecord $1.;
      format Gender $6.;
      format Race $10.;
      format Purpose $20. ; 
      format Age 
             InterestRate 
             Installment 
             LogAnnualInc
             DebtIncRatio 
             FICOScore 
             CreditLineAge 
             RevBalance 
             RevUtilization 
             Inquiries6Mnths 
             Delinquencies2Yrs best32.
             ;
      input
            CreditPolicy $  
            Purpose $ 
            InterestRate 
            Installment 
            LogAnnualInc
            DebtIncRatio 
            FICOScore 
            CreditLineAge 
            RevBalance
            RevUtilization
            Inquiries6Mnths 
            Delinquencies2Yrs 
            PublicRecord $
            Default $
            Age
            Race $
            Gender $
      ;
     Label
            Age               = "Age"
            CreditPolicy      = "Meets Lending Club Credit Underwriting Policy (0/1)"
            CreditLineAge     = "Length of Credit Line in Days"
            DebtIncRatio      = "Debt to Income Ratio"
            Default           = "Loan has not been Repaid"
            Delinquencies2Yrs = "Credit Delinquencies in the last 2 Years"
            FICOScore         = "FICO Credit Score"
            Gender            = "Gender"
            Inquiries6Mnths   = "Credit Inquiries in the last 6 Months"
            InterestRate      = "Interest Rate"
            Installment       = "Monthly Installment"
            LogAnnualInc      = "Natural Log of Self Reported Annual Income"
            PublicRecord      = "Public Record"
            Purpose           = "Purpose of the Loan"
            Race              = "Race"
            RevBalance        = "Revolving Balance"
            RevUtilization    = "Revolving Utilitization"           
      ;  
  if _ERROR_ then call symputx('_EFIERR_',1);  /* set ERROR detection macro variable */
run;

*************************************************;
**                                             **;
**   STEP 2: EXPLORE THE DATA                  **;
**                                             **;
*************************************************;

************************************************************************;
** Review the proc CONTENTS, proc MEAN, and print 10 observations     **;
************************************************************************;
ods proctitle;
proc contents data = &WBDataLib..&inputData.;
  ods exclude enginehost;
run;

title "Summary Statistics of Lending Club Loan Data";
proc means data = &WBDataLib..&inputData. n nmiss mean min max std;
  ods exclude sortinfo;
run;

title "First 10 Rows of Lending Club Loan Data";
proc print data=&WBDataLib..&inputData.(obs=10);
run; 
title;

/* Cleaning out, did I clean out too much? */
