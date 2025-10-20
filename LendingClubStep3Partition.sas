*************************************************;
**                                             **;
**   STEP 3: PARTITION THE DATA                **;
**                                             **;
*************************************************;


****************************************************************************;
** create a 60/30/10 split, save the hold out data in a separate data set **;
****************************************************************************;
proc partition data=&WBDataLib..&inputData partind samppct=60 samppct2=30;
	by Default;
	output out=lendPART;
	ods exclude OutputCasTables STRAFreq;
run;

title 'Partitioned Lending Club Data';
proc freq data=lendPART;
table _PartIND_;
run;
title;

data lendTEST(drop=_partind_);
   set lendPART(where=(_partind_=0));
run;

data lendPART;
   set lendPART(where=(_partind_ in (1,2)));
run;

ods noproctitle;
title 'Training Data';
proc freq data=lendPART;
  table default;
run;

title 'Hold Out Sample';
proc freq data=lendTEST;
table default;
run;
title;

