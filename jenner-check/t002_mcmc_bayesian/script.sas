options obs=100;

/* Bayesian model from the README — downstream use of %partitionedDataMatrix output.
   This shows the PROC MCMC step that follows the %partitionedDataMatrix macro:
   after the macro produces mydata3 with lagged covariates, we fit a
   Bayesian logistic model using valid moment conditions. */
data obesity;
  input bmi_bin race_ alcohol_0 feelingscale_0 tvhrs_0 activityscale_0
                     alcohol_1 feelingscale_1 tvhrs_1 activityscale_1
                     alcohol_2 activityscale_2 activityscale_3;
  datalines;
0 0 2 5 3 4 3 4 2 3 4 3 2
1 1 1 7 5 2 2 6 4 3 3 2 1
0 0 3 4 2 5 4 3 3 4 5 4 3
1 1 2 6 4 3 3 5 5 2 4 3 4
0 0 1 5 1 6 2 4 1 5 3 2 1
1 1 3 8 3 4 4 7 3 3 5 4 5
0 0 0 4 2 3 1 3 2 2 2 1 0
1 1 2 7 4 5 3 6 4 4 4 3 3
0 0 4 5 5 2 5 4 5 1 6 5 4
1 1 1 6 2 4 2 5 2 3 3 2 2
0 0 3 3 3 3 4 2 3 3 5 3 1
1 1 0 8 1 5 1 7 1 4 2 1 0
0 0 2 4 4 4 3 3 4 2 4 2 3
1 1 1 6 3 3 2 5 3 3 3 3 4
0 0 4 5 2 5 5 4 2 5 6 4 2
;
run;

/* Fit partitioned valid moments Bayesian logistic model:
   parms b0-b12 correspond to intercept + race + the lagged predictors
   from the partitioned data matrix (current + lag-1 + lag-2 measurements) */
proc mcmc data=obesity NBI=200 nmc=1000 THIN=5 seed=7465 stats=all;
  parms b0-b12;
  prior b: ~ normal (0, var=10000);
  mu=b0+b1*race_+b2*alcohol_0+b3*FEELINGSCALE_0+b4*TVHRS_0+b5*ACTIVITYSCALE_0
     +b6*ALCOHOL_1+b7*FEELINGSCALE_1+b8*TVHRS_1+b9*ACTIVITYSCALE_1
     +b10*ALCOHOL_2+b11*ACTIVITYSCALE_2+b12*ACTIVITYSCALE_3;
  MU1=EXP(MU)/(1+EXP(MU));
  model bmi_bin~binomial(1, p=MU1);
run;
