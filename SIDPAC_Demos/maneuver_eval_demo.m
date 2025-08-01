%
%  MANEUVER_EVAL_DEMO  Demonstrates flight maneuver data evaluation.
%
%  Usage: maneuver_eval_demo;
%
%  Description:
%
%    Demonstrates flight maneuver data evaluation
%    using data from the F-16 nonlinear aircraft simulation.  
%
%  Input:
%
%    None
%
%  Output:
%
%    2D plots
%

%
%    Calls:
%      sid_plot_setup.m
%      plotfdata.m
%      regchk.m
%      lesq.m
%      r_colores.m
%      plotpest.m
%      regmclin.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      07 Feb 2012 - Created and debugged, EAM.
%
%  Copyright (C) Eugene A. Morelli
%
%  This software and/or technical data carry no warranty 
%  of any kind, either expressed, implied, or statutory. 
%
%  Please email bug reports or suggestions for improvements to:
%
%      e.a.morelli@nasa.gov
%

%
%  Close all figures.
%
close all;
%
%  Load simulated F-16 flight data.
%
load 'f16_05A_lon_doublet_data.mat'
%
%  Plot the flight data.
%
sid_plot_setup,
set(gcf,'Name','F-16 Simulated Flight Data','Position',[0.5000 0.3514 0.4958 0.5857]),
plotfdata(fds,[2,4,6,9,13,14],2,[0:2:12]);
ylabel('{\it\delta_s } (deg)'),
fprintf('\n\n The figure shows F-16 simulated flight data ')
fprintf('\n for a longitudinal doublet maneuver at a ')
fprintf('\n reference flight condition of 5 deg angle of attack. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Check regressor correlations in the time domain.
%
fprintf('\n\n Now check for high pairwise correlations ')
fprintf('\n and low signal-to-noise ratios for typical ')
fprintf('\n longitudinal regressors in the time domain:')
fprintf('\n\n x = [ alpha, q, ds ]')
fprintf('\n\n Press any key to continue ...'),pause,
%
t=fds.t;
fdata=fds.fdata;
x=fdata(:,[4,6,14]);
[reg,cor,snr,xs,xctf] = regchk(x,t,1);
%
%  Show diagnostic for a pairwise correlated regressor
%  and a regressor with low signal-to-noise.
%
fprintf('\n\n The diagnostic output shows that the ')
fprintf('\n model regressors are suitable for the ')
fprintf('\n modeling task.  To verify, estimate linear ')
fprintf('\n model parameters from the noisy data and ')
fprintf('\n compare the results to finite difference values ')
fprintf('\n from the underlying nonlinear aircraft simulation. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Model parameters estimated from the data.
%
Cm=fdata(:,65);
qhat=x(:,2)*d2r*c.cbar/(2*x0(1));
xr=[x(:,1)*d2r,qhat,x(:,3)*d2r];
nr=size(xr,2);
%
[ym,pm,crbm,s2m]=lesq([xr,ones(npts,1)],Cm);
[crbm,crbom]=r_colores([xr,ones(npts,1)],Cm);
serrm=sqrt(diag(crbm));
%
%  Model parameters from simulation finite differences.
%  (done already, with results in the input data file)
%
% iu=2;
% ix=[3,5]';
% [A,B]=lnze_aero(u0,x0,c,iu,ix,[d2r,d2r,1]');
% pms=[A(3,:),B(3,:)]';
%
%  Comparison plots.
%
%  Cm parameters.
%
sid_plot_setup,
plotpest([pm(1:nr),pms],[serrm(1:nr),zeros(nr,1)],[],[],{'Cma';'Cmq';'Cmds'});
legend({'Estimated';'Finite Difference'},'Location','East'),
title('Pitching Moment Parameters','FontSize',10,'FontWeight','bold','FontAngle','italic'),
%
fprintf('\n\n The plot shows that the estimated parameters ')
fprintf('\n are accurate with appropriate error bounds. ')
fprintf('\n This demonstrates that the data has sufficient ')
fprintf('\n information content for accurate modeling. ')
fprintf('\n\n Press any key to continue ...'),pause,
close,
%
%
%  High pairwise correlation.
%
%
fprintf('\n\n Now add a highly correlated ')
fprintf('\n regressor and re-run the analysis. ')
fprintf('\n\n Press any key to continue ...'),pause,
xrc=[xr,0.015*xs(:,2)];
[regc,corc,snrc] = regchk(xrc,t,1);
fprintf('\n\n The diagnostic output accurately identifies the ')
fprintf('\n highly correlated regressors. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Model parameters estimated from the data.
%
[ymc,pmc,crbmc,s2mc]=lesq([xrc,ones(npts,1)],Cm);
[crbmc,crbomc]=r_colores([xrc,ones(npts,1)],Cm);
serrmc=sqrt(diag(crbmc));
%
%  Cm parameters.
%
plotpest([pmc(1:nr+1),[pms;0]],[serrmc(1:nr+1),zeros(nr+1,1)],[],[],{'Cma';'Cmq';'Cmds';'Cmpcr'});
legend({'Estimated';'Finite Difference'},'Location','East'),
title('Pitching Moment Parameters','FontSize',10,'FontWeight','bold','FontAngle','italic'),
%
fprintf('\n\n The plot shows that the estimated parameters ')
fprintf('\n are no longer accurate with appropriate error bounds. ')
fprintf('\n This demonstrates that high pairwise regressor correlations ')
fprintf('\n result in inaccurate parameter estimation. ')
fprintf('\n\n Note that this can be corrected using prior information ')
fprintf('\n or a better experiment design. ')
fprintf('\n\n Press any key to continue ...'),pause,
close,
%
%
%  Low signal-to-noise ratio.
%
%
fprintf('\n\n Now make one regressor very noisy, lowering ')
fprintf('\n the signal-to-noise ratio for that regressor. ')
fprintf('\n\n Press any key to continue ...'),pause,
xrsn=xr;
xrsn(:,2)=xrsn(:,2) + rms(xrsn(:,2))*randn(npts,1);
[regsn,corsn,snrsn]=regchk(xrsn,t,1);
fprintf('\n\n The diagnostic output accurately identifies the ')
fprintf('\n regressor with low signal-to-noise ratio. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Model parameters estimated from the data.
%
[ymsn,pmsn,crbmsn,s2msn]=lesq([xrsn,ones(npts,1)],Cm);
[crbmsn,crbomsn]=r_colores([xrsn,ones(npts,1)],Cm);
serrmsn=sqrt(diag(crbmsn));
%
%  Cm parameters.
%
sid_plot_setup,
plotpest([pmsn(1:size(xrsn,2)),pms],[serrmsn(1:size(xrsn,2)),zeros(3,1)],[],[],{'Cma';'Cmq';'Cmds'});
legend({'Estimated';'Finite Difference'},'Location','East'),
title('Pitching Moment Parameters','FontSize',10,'FontWeight','bold','FontAngle','italic'),
%
fprintf('\n\n The plot shows that the estimated parameters ')
fprintf('\n are no longer accurate with appropriate error bounds. ')
fprintf('\n This demonstrates that low signal-to-noise for ')
fprintf('\n any regressor produces inaccurate parameter estimation. ')
fprintf('\n\n Note that this can be corrected using prior information ')
fprintf('\n or a better experiment design. ')
fprintf('\n\n Press any key to continue ...'),pause,
close,
%
%
%  High multiple correlations.
%
%
fprintf('\n\n Now add a regressor that is highly correlated ')
fprintf('\n with two of the other regressors and re-run the analysis. ')
fprintf('\n\n Press any key to continue ...'),pause,
xrm=[xr,0.01*xs(:,1)+0.003*xs(:,2)];
[regm,corm,snrm] = regchk(xrm,t,1);
fprintf('\n\n In this case, there is a correlation')
fprintf('\n among regressors 1, 2, and 4, but the pairwise ')
fprintf('\n correlation diagnostic does not identify ')
fprintf('\n the multiple correlation.  Multiple regressor ')
fprintf('\n correlations are masked when using a pairwise ')
fprintf('\n diagnostic, because any correlated regressors ')
fprintf('\n not involved in the pairwise diagnostic cause ')
fprintf('\n what looks like a decorrelation for the two ')
fprintf('\n regressors involved in the pairwise diagnostic. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Model parameters estimated from the data.
%
%  Include a model term for the multiple correlation regressor.
%
[ymm,pmm,crbmm,s2mm,xmm,svm]=lesq([xrm,ones(npts,1)],Cm);
[crbmm,crbomm]=r_colores([xrm,ones(npts,1)],Cm);
serrmm=sqrt(diag(crbmm));
%
%  Cm parameters.
%
plotpest([pmm(1:nr+1),[pms;0]],[serrmm(1:nr+1),zeros(nr+1,1)],[],[],{'Cma';'Cmq';'Cmds';'Cmmcr'});
legend({'Estimated';'Finite Difference'},'Location','East'),
title('Pitching Moment Parameters','FontSize',10,'FontWeight','bold','FontAngle','italic'),
%
fprintf('\n\n The plot shows that the estimated parameters ')
fprintf('\n are no longer accurate with appropriate error bounds. ')
fprintf('\n This demonstrates that high multiple regressor correlations ')
fprintf('\n result in inaccurate parameter estimation. ')
fprintf('\n\n Note that this can be corrected using prior information ')
fprintf('\n or a better experiment design. ')
fprintf('\n\n Press any key to continue ...'),pause,
fprintf('\n\n Now apply multiple collinearity diagnostics ')
fprintf('\n based on orthogonalization techniques. ')
fprintf('\n\n Press any key to continue ...'),pause,
fprintf('\n'),
%
%  Multiple collinearity check.
%
[vdp,vif,reg,xn,xno] = regmclin(xrm);
vif,
if ~isempty(reg)
  for j=1:length(reg),
    fprintf('\n Multiple collinearity detected using Variance Inflation Factor (VIF) '),
    fprintf('\n\n Variance Inflation Factor (VIF) = %.2f for regressor %i \n\n',vif(reg(j)),reg(j)),
  end
end
vdp,
for j=1:size(vdp,1),
  indx=find(abs(vdp(:,j))>0.9);
  if ~isempty(indx)
    nmc=length(indx);
    if nmc > 2
      fprintf('\n Multiple collinearity detected using Variance Decomposition Proportions (VDP) '),
      fprintf('\n\n Multiple collinear regressors are :  '),
      for k=1:nmc,
        fprintf(' %i ',indx(k)),
      end
      fprintf(' \n\n'),
    end
  end
end
%
%  Save results.
%
save 'maneuver_eval_demo_results.mat'
fprintf(['\n\n Results saved in: maneuver_eval_demo_results.mat ']),
%
fprintf('\n\n End of Demonstration \n\n')
return
