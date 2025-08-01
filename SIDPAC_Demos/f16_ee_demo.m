%
%  F16_EE_DEMO  Demonstrates time-domain equation-error modeling using F-16 simulation data.
%
%  Usage: f16_ee_demo;
%
%  Description:
%
%    Demonstrates equation-error modeling in the time domain
%    using data from the F-16 nonlinear aircraft simulation.  
%
%  Input:
%
%    None
%
%  Output:
%
%    2D plots
%    Modeling results
%

%
%    Calls:
%      sid_plot_setup.m
%      plotfdata.m
%      regchk.m
%      cmpdyn.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      20 Sep 2017 - Created and debugged, EAM.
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
load 'f16_05A_msswp_data.mat'
%
%  Plot the flight data.
%
sid_plot_setup,
set(gcf,'Name','F-16 Simulated Flight Data','Position',[0.4729 0.0567 0.5229 0.8808]),
plotfdata(fds,[2,3,4,5,6,7,13,15,14,16],2);
axes=get(gcf,'Children');
set(axes(3),'YLim',[-2 2]);
set(axes(5),'YLim',[-4 4]);
set(axes(7),'YLim',[-10 10]);
fprintf('\n\n The figure shows F-16 simulated flight data ')
fprintf('\n for a three-axis optimized multi-sine maneuver at a ')
fprintf('\n reference flight condition of 5 deg angle of attack. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Check longitudinal regressors in the time domain.
%
fprintf('\n\n Check for high pairwise correlations ')
fprintf('\n and low signal-to-noise ratios for typical ')
fprintf('\n longitudinal regressors in the time domain:')
fprintf('\n\n x = [ alpha, q, ds ]')
fprintf('\n\n Press any key to continue ...'),pause,
%
t=fds.t;
fdata=fds.fdata;
%
%  Diagnostic for longitudinal regressors. 
%
xg=fdata(:,[4,6,14]);
[regg,corg,snrg,xsg,xctfg] = regchk(xg,t,1);
fprintf('\n\n The diagnostic output shows that the ')
fprintf('\n model regressors are suitable for the ')
fprintf('\n modeling task.  To verify, estimate linear ')
fprintf('\n model parameters from the noisy data and ')
fprintf('\n compare the results to finite difference values ')
fprintf('\n from the underlying nonlinear aircraft simulation. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Estimate longitudinal linear model from the data.
%
[sysg,syssg,evg,evsg] = cmpdyn(fdata,c,1);
title('F-16 Longitudinal Eigenvalues in the Complex Plane','FontSize',10,'FontAngle','Italic','FontWeight','bold'),
fprintf('\n\n The plot shows that the longitudinal linear model')
fprintf('\n estimated from the noisy data is a close match to the')
fprintf('\n longitudinal dynamic model extracted from the underlying ')
fprintf('\n F-16 nonlinear simulation. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
fprintf('\n\n Now repeat the analysis for the lateral dynamics,')
fprintf('\n using the same data.')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Check lateral regressors in the time domain.
%
fprintf('\n\n Check for high pairwise correlations ')
fprintf('\n and low signal-to-noise ratios for typical ')
fprintf('\n lateral regressors in the time domain:')
fprintf('\n\n x = [ beta, p, r, da, dr ]')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Diagnostic for lateral regressors. 
%
xt=fdata(:,[3,5,7,15,16]);
[regt,cort,snrt,xst,xctft] = regchk(xt,t,1);
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Estimate lateral linear model from the data.
%
[syst,sysst,evt,evst] = cmpdyn(fdata,c,2);
title('F-16 Lateral Eigenvalues in the Complex Plane','FontSize',10,'FontAngle','Italic','FontWeight','bold'),
fprintf('\n\n The plot shows that the lateral linear model')
fprintf('\n estimated from the noisy data is a close match to the')
fprintf('\n lateral dynamic model extracted from the underlying ')
fprintf('\n F-16 nonlinear simulation. ')
%
%  Save results.
%
save 'f16_ee_demo_results.mat'
fprintf(['\n\n Results saved in: f16_ee_demo_results.mat ']),
%
fprintf('\n\n End of Demonstration \n\n')
return
