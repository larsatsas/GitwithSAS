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
**  This part contains the following module:                          **;
*************************************************;
**                                             **;
**   STEP 2: EXPLORE THE DATA                  **;
**                                             **;
*************************************************;

/* Set up the home folder based on the environment */
%let home_folder = %sysget(HOME);
libname Lend "&home_folder./data";
libname LendFMT "&home_folder./formats";
options FMTSEARCH=(LendFMT);

%let WBDataLib  = Lend;                * libref for workbench data             *;
%let inputData  = LCLoanData;          * input table                           *;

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

/* Now we got our stuff back from Git that we accidentally deleted */
************************************************************************;
** Create user defined formats to improve the readability of output   **;
************************************************************************;
proc format library=LendFMT; 
  value posneg
			 low - -.000000001 = 'Negative Number'
				   	           0 = '0'
      0.000000001 - high = 'Positive Number'
  		;
  value agegroup
      low-14  = 'Children'
        14-24 = 'Youth'
        25-44 = 'Young Adult'
        45-64 = 'Middle Aged Adults'
      65-high = 'Seniors'
      ;
  value clage
			          low - -.000000001 = 'Negative Number'
				   	                    0 = '0'
       0.000000001-364.9999999999 = 'Less than a year'
              365-1824.9999999999 = '1-5 years'   
             1825-3649.9999999999 = '6-10 years'  
             3650-7299.9999999999 = '11-20 years' 
            7300-10949.9999999999 = '21-30 years'  
           10950-14599.9999999999 = '31-40 years' 
           14600-18249.9999999999 = '41-50 years' 
                       18250-high = 'Greater than 50 years' 
      ;
  value debtinc
		  low - -.000000001 = 'Negative Number'
				   	          0 = '0'
               .01-5.50 = '1 to 5%' 
             5.51-10.50 = '6 to 10%' 
            10.51-15.50 = '11 to 15%'
            15.51-20.50 = '16 to 20%'
            20.51-25.50 = '21 to 25%'
            25.51-30.50 = '25 to 30%'
                  other = 'Greater than 30%'
      ;
  value delinq
		  low - -.000000001 = 'Negative Number'
				   	          0 = '0'
                      1 = '1'  
                      2 = '2' 
                    3-5 = '3 to 5'
                   6-10 = '6 to 10'
                  11-15 = '11 to 15'
                  15-20 = '15 to 20'
                20-high = 'Greater than 20'
      ;
  value fico
      350-579 = 'Poor (350-579)' 
      580-669 = 'Fair (580-669)' 
      670-739 = 'Good (670-739)' 
      740-799 = 'Very Good (740-799)'
      800-850 = 'Exceptional (800-850)'
      other = 'other'
      ;
  value inquiries
		  low - -.000000001 = 'Negative Number'
				   	          0 = '0'
                      1 = '1'       
                    2-5 = '2-5'  
                   6-10 = '6-10'  
                  11-15 = '11-15'
                  16-20 = '16-20'
                  21-25 = '21-25'
                  26-30 = '26-30'
                  31-35 = '31-35'
                36-high = 'Greater than 35'
       ;
  value install
		  low - -.000000001 = 'Negative Number'
				   	          0 = '0'
            .01-100.99  = '$0 to $100'   
            101-200.99  = '$101 to $200'  
            201-300.99  = '$201 to $300' 
            301-400.99  = '$301 to $400'   
            401-500.99  = '$401 to $500'  
            501-600.99  = '$501 to $600' 
            601-700.99  = '$601 to $700' 
            701-800.99  = '$701 to $800'  
            801-900.99  = '$801 to $900' 
            901-1001.99 = '$901 to $1000' 
                  other = 'Greater than $1000'
         ;
  value interest
		  low - -.000000001 = 'Negative Number'
				   	          0 = '0%'
            .0001-.0449 = '1-4%'
             .045-.0549 = '5%'
             .055-.0649 = '6%'
             .065-.0749 = '7%'
             .075-.0849 = '8%'
             .085-.0949 = '9%'
             .095-.1049 = '10%'
             .105-.1149 = '12%'
             .115-.1249 = '12%'
             .125-.1349 = '13%'
             .135-.1449 = '14%'
             .145-.1549 = '15%'
             .155-.1649 = '16%'
             .165-.1749 = '17%'
             .175-.1849 = '18%'
             .185-.1949 = '19%'
             .195-.2049 = '20%'
             .205-.2149 = '21%'
             .215-.2249 = '22%'
                  other = 'Greater than 22%'
        ;
  value nloginc
		  low - -.000000001 = 'Negative Number'
	        0-6.999999999 = 'Less than 7'
          7-7.999999999 = '7'  
          8-8.999999999 = '8' 
          9-9.999999999 = '9'
        10-10.999999999 = '10'  
        11-11.999999999 = '11' 
        12-12.999999999 = '12'
        13-13.999999999 = '13'  
        14-14.999999999 = '14' 
                15-high = 'Greater than 15'
         ;
  value revbal
		  low - -.000000001 = 'Negative Number'
				   	          0 = '0'
          .01-499.99999 = '$0 to $499'   
          500-999.99999 = '$500 to $999'  
        1000-4999.99999 = '$1000 to $4999' 
        5000-9999.99999 = '$5000 to $9999'   
      10000-19999.99999 = '$10,000 to $20,000' 
      20000-29999.99999 = '$20,000 to $30,000'
      30000-39999.99999 = '$30,000 to $40,000'
      40000-49999.99999 = '$40,000 to $50,000'
             50000-high = 'Greater than $50,000'
       ;
  value revutil
		        low - -.000000001 = 'Negative Number'
				        	          0 = '0'
            0.000000000001-10 = 'under 10%'  
       10.0000000000001-20.50 = '10 to 20%'  
       20.5000000000001-30.50 = '20 to 30%'
       30.5000000000001-40.50 = '30 to 40%'
       40.5000000000001-50.50 = '40 to 50%'
       50.5000000000001-60.50 = '50 to 60%'
       60.5000000000001-70.50 = '60 to 70%'
       70.5000000000001-80.50 = '70 to 80%'
       80.5000000000001-90.50 = '80 to 90%'
       90.5000000000001-100   = '90 to 100%'
      100.0000000000001-high  = 'Greater than 100%'
      ;
run;

************************************************************************;
** Review the distribution of each field in tabular format            **;
************************************************************************;
proc freq data = &WBDataLib..&inputData.;
  tables CreditLineAge CreditPolicy DebtIncRatio Default Delinquencies2Yrs FICOscore 
         Inquiries6Mnths Installment InterestRate LogAnnualInc PublicRecord Purpose
         RevBalance RevUtilization Age Race Gender
         / nocum
          ;
  format Age               ageGroup.
         CreditLineAge     clage.
         DebtincRatio      debtinc.
         Delinquencies2Yrs delinq.
         FICOscore         fico.
         Inquiries6Mnths   inquiries.
         Installment       install.
         InterestRate      interest.
         LogAnnualInc      nloginc.         
         RevBalance        revbal.
         RevUtilization    revutil.
        ;
  run;

************************************************************************;
** Graph the distribution of the target variable                      **;
************************************************************************;
proc freq data=&WBDataLib..&inputData. noprint;
    tables default / out=defaultFREQ;
run;

proc sgplot data=defaultFREQ;
    hbar default / response=Count stat=percent
                   tip=(default count)
                   tiplabel=(auto 'Percent of Borrowers')
                   fillattrs=(color=darkblue transparency=.4)
                   dataskin=pressed;
    yaxis label='Default';
    xaxis label='Percent of Borrowers';
    title 'Distribution of Default';
run;

************************************************************************;
** Investigate the relationship between FICOScore and Default         **;
************************************************************************;
proc sort data=&WBDataLib..&inputData.;
    by default;
run;

ods noproctitle;
title "What is the relationship between FICO Score and Default?";
footnote italic 'NOTE: The distribution of borrowers who default is to the left of those who repay their loans.';
proc univariate data=&WBDataLib..&inputData.;
    class default;
    var FICOscore;  
    histogram FICOscore / overlay vaxislabel='Percent of Borrowers' endpoints= 600 to 850 by 25; 
    ods exclude Moments BasicMeasures ExtremeObs Quantiles TestsForLocation; 
run;
title;
footnote;

************************************************************************;
** Graph the distribution of Race and Gender                          **;
************************************************************************;
proc freq data=&WBDataLib..&inputData. noprint;
    by default;
    tables race*gender / out=raceFREQ;
run;

footnote italic 'NOTE: Is each group within Gender/Race fairly represented?';
proc sgplot data=raceFREQ;
   vbar gender / response=Count stat=percent
                 group=race
                 groupdisplay=stack
                 grouporder=descending
                 tip=(gender race count)
                 tiplabel=(auto auto 'Percent of Borrowers')
                 dataskin=pressed;
    yaxis label='Percent of Borrowers';
    xaxis label='Gender';
    keylegend / sortorder=ascending;
    title 'Gender Distribution across Race';
run;
footnote;

***************************************************************************;
** Investigate the relationship between Debt to Income Ratio and Default **;
***************************************************************************;
Title 'Debt to Income Ratio across Default';
footnote italic 'NOTE: There is a higher proportion of Default borrowers with Debt to Income above 16%';
proc sgpanel data=&WBDataLib..&inputData.;
    format debtincratio debtinc.;
    panelby default;
    histogram debtincratio / nbins=6
                             fillattrs=(color=darkred transparency=.3)
                             dataskin=pressed;
run;
footnote;
title;
