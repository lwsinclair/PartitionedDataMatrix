options obs=100;

/* Mock longitudinal panel dataset for partitioned data matrix analysis
   N=12 subjects, T=3 time points
   Demonstrates PROC IML matrix operations from %partitionedDataMatrix:
   reshape panel data, compute cross-time correlations, build lag structure
*/
data mockpanel;
  input id wave bmi_bin alcohol tvhrs;
  datalines;
1 1 0 2 3
1 2 1 3 2
1 3 0 4 2
2 1 1 1 5
2 2 1 2 4
2 3 1 3 5
3 1 0 0 2
3 2 0 1 3
3 3 1 2 2
4 1 1 3 6
4 2 0 4 5
4 3 0 3 6
5 1 0 1 1
5 2 0 2 1
5 3 1 1 2
6 1 1 2 4
6 2 1 3 3
6 3 1 4 4
7 1 0 0 2
7 2 1 1 2
7 3 0 2 3
8 1 0 3 5
8 2 0 4 4
8 3 1 4 5
9 1 1 1 1
9 2 1 2 2
9 3 0 2 1
10 1 0 2 3
10 2 0 3 2
10 3 0 4 3
11 1 1 0 4
11 2 1 1 3
11 3 1 2 4
12 1 0 3 2
12 2 1 2 3
12 3 0 1 2
;
run;

/* Demonstrate the PROC IML matrix reshaping and cross-time correlation
   from %partitionedDataMatrix — these are the rho() and stddev() operations */
proc iml;
  use mockpanel;
  read all var {alcohol tvhrs} into Zmat;
  read all var {bmi_bin} into Y;
  read all var {id} into ID;
  read all var {wave} into time;
  close mockpanel;

  N = ncol(unique(ID));   * Number of subjects;
  T = max(time);           * Number of time points;

  title2 "Panel: N subjects and T time points";
  print N T;

  * Reshape outcome into N x T matrix (same as macro's shape() calls);
  Ymat = shape(Y, N, T);
  title2 "bmi_bin outcome — subjects (rows) by wave (cols)";
  print Ymat;

  * Compute cross-time correlation between alcohol and outcome;
  * (implements the rho() function from %partitionedDataMatrix);
  abm = j(N, 2*T, .);
  abm[,1:T]   = shape(Y, N);
  abm[,T+1:2*T] = shape(Zmat[,1], N);
  corr_all = corr(abm);
  rho = corr_all[1:T, T+1:2*T];
  title2 "Cross-time correlations: bmi_bin vs alcohol (T x T rho matrix)";
  print rho;

  * Build partitioned data matrix with lag-1 alcohol covariate;
  lag1_alc = j(N*T, 1, 0);
  do i = 1 to N;
    if i > 1 then
      lag1_alc[(i-1)*T+1 : i*T - 1] = Zmat[(i-2)*T+2 : (i-1)*T, 1];
  end;

  * Assemble: ID, wave, outcome, current alcohol, lag-1 alcohol;
  PDM = ID || time || Y || Zmat[,1] || lag1_alc;
  title2 "Partitioned Data Matrix: id wave bmi_bin alcohol_0 alcohol_1";
  print PDM[c={id wave bmi_bin alcohol_0 alcohol_1}];

quit;
