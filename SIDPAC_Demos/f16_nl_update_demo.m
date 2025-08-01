%
%  F16_NL_UPDATE_DEMO  Demonstrates time-domain updating using the F-16 nonlinear simulation.
%
%  Usage: f16_nl_update_demo;
%
%  Description:
%
%    Demonstrates time-domain nonlinear aerodynamic 
%    model updating using the F-16 nonlinear simulation.  
%
%
%  Input:
%
%    None
%
%  Output:
%
%    graphics
%
%

%
%    Calls:
%      f16_flt_data.m
%      f16_evr.m
%      f16_sim_data.m
%      compfmc.m
%      compmcrp.m
%      vis_gui.m
%      smoo.m
%      mof.m
%      model_disp.m
%      sid_plot_setup.m
%      comfun.m
%      lesq.m
%      reggen.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      18 Apr 2017 - Created and debugged, EAM.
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
%  Use the irun flag to skip initial parts 
%  of the demo for development purposes. 
%
if ~exist('irun','var') || irun==1
  irun=0;
  load 'f16_nl_example_data.mat';
%
%  Generate simulated flight data with signal-to-noise 
%  ratio 20, flight increments on, with plots.
%
  snr=20;
  lai=2;
  lplot=1;
  [fdata,t] = f16_flt_data(up,t,snr,lai,lplot);
  axes=get(gcf,'Children');
  set(axes(2),'YLim',[-2 2]);
  fds.t=t;
  fds.fdata=fdata;
  fprintf(' Press any key to continue ...'),pause,
%
%  Define the explanatory variable subspace 
%  for the local surface modeling based on 
%  the simulation database.
%
  fprintf('\n\n Now generate the data for local surface modeling ')
  fprintf('\n using the simulation database in the ranges defined ')
  fprintf('\n by the flight test maneuver.  ')
  fprintf('\n\n Press any key to continue ...'),pause,
%
%  Automatic mode, find subspace limits from the flight data with default
%  number of database interrogation points.
%
  fprintf('\n\n\n Flight data limits with default number of interrogation points: ')
  evr = f16_evr(fds,1);
%
%  For the database interrogation, use the same number 
%  of data points specified in evr_sav and adjust 
%  all the .del fields in evr accordingly.  
%
  fnames = fieldnames(evr);
  nvar=length(fnames);
  findx=ones(nvar,1);
  fprintf('\n\n Taylor series expansion point:\n')
  for j=1:nvar,
    findx(j)=find(strcmp(['  ',fnames{j},' '],fds.varlab));
    fprintf('\n   %8s  = %7.3f ',fnames{j},evr.(fnames{j}).fval);
    evr.(fnames{j}).n=evr_sav.(fnames{j}).n;
    if evr.(fnames{j}).n > 1
      evr.(fnames{j}).del=(max(fdata(:,findx(j))) - min(fdata(:,findx(j))))/(evr.(fnames{j}).n-1);
    else
      evr.(fnames{j}).del=evr.(fnames{j}).lim(2)-evr.(fnames{j}).lim(1);
    end
  end
  fprintf('\n\n\n Flight data limits with selected number of interrogation points: ')
  evr=f16_evr(fds,1,evr);
%
%  Generate and visualize the simulation data 
%  for local surface modeling. 
%
%  Aerodynamic increments are off, 
%  because c does not contain the .lai field. 
%
  fprintf('\n Working ...')
  [CX,CY,CZ,C1,Cm,Cn,CD,CL,x,xnames] = f16_sim_data(evr,c);
  ts=[1:length(CZ)]';
%
%  Center the flight data and the simulation database data for 
%  the local surface modeling.  
%
%  Simulation database, x = explanatory variable data, xc = centered explanatory variable data.
%  Flight data, xf = explanatory variable data, xfc = centered explanatory variable data.
%
  niv=size(x,2);
  xc=x;
  npts=size(fdata,1);
  xf=zeros(npts,niv);
  xfc=xf;
  ivar=ones(niv,1);
  for j=1:niv,
    xc(:,j)=x(:,j) - evr.(xnames{j}).fval;
    ivar(j)=find(strcmp(['  ',xnames{j},' '],fds.varlab));
    xf(:,j)=fdata(:,ivar(j));
    xfc(:,j)=xf(:,j) - evr.(xnames{j}).fval;
%
%  Use non-dimensional angular rates.
%
    if ivar(j)==5 || ivar(j)==7
      x(:,j)=x(:,j)*d2r*c.bspan./(2*mean(fdata(:,2)));
      xc(:,j)=xc(:,j)*d2r*c.bspan./(2*mean(fdata(:,2)));
      xf(:,j)=xf(:,j)*d2r*c.bspan./(2*mean(fdata(:,2)));
      xfc(:,j)=xfc(:,j)*d2r*c.bspan./(2*mean(fdata(:,2)));
    end
    if ivar(j)==6
      x(:,j)=x(:,j)*d2r*c.cbar./(2*mean(fdata(:,2)));
      xc(:,j)=xc(:,j)*d2r*c.cbar./(2*mean(fdata(:,2)));
      xf(:,j)=xf(:,j)*d2r*c.cbar./(2*mean(fdata(:,2)));
      xfc(:,j)=xfc(:,j)*d2r*c.cbar./(2*mean(fdata(:,2)));
    end
%
%  Change units from deg to rad.
%
    if ivar(j)==3 || ivar(j)==4 || ivar(j)==14 || ivar(j)==15 || ivar(j)==16
      x(:,j)=x(:,j)*d2r;
      xc(:,j)=xc(:,j)*d2r;
      xf(:,j)=xf(:,j)*d2r;
      xfc(:,j)=xfc(:,j)*d2r;
    end
  end
%
%  Compute non-dimensional force and moment coefficients from the flight data.
%
  fdata = compfmc(fdata);
%
  CXf=fdata(:,61);
  CYf=fdata(:,62);
  CZf=fdata(:,63);
%
  CDf=fdata(:,67);
  CYwf=fdata(:,68);
  CLf=fdata(:,69);
%
  C1f=fdata(:,64);
  Cmf=fdata(:,65);
  Cnf=fdata(:,66);
%
%  Correct the non-dimensional moment coefficients
%  from flight data, which is computed at the actual CG,
%  to the reference CG, where the wind tunnel data is based.
%  This step is omitted for the demonstration, to avoid
%  blending the CZ and Cm flight increments.  
%
%   rp=[c.xcgr*c.cbar*12,0,0];
%   [C1f,Cmf,Cnf] = compmcrp(fdata,rp);
  fprintf('\n\n Done ')
%
%  Now show the flight data with a surface plot 
%  of the data from the simulation database.  
%
  fprintf('\n\n Now use the 3D viewer to examine the data')
  fprintf('\n in the subspace defined by the flight test')
  fprintf('\n maneuver.  The flight data show a clear ')
  fprintf('\n difference for CZ and Cm between simulation ')
  fprintf('\n database and flight, because of the flight ')
  fprintf('\n increments applied when generating the flight data.')
  fprintf('\n\n Press any key to continue ... \n'),pause,
  vis_gui,
  fprintf('\n\n Press any key to continue ... \n'),pause,
%
%  Use the global smoother to estimate the noise levels on 
%  the CZ and Cm nondimensional coefficients, which 
%  are the dependent variables for the modeling. 
%
  fprintf('\n\n\n Use an optimal global Fourier smoother ')
  fprintf('\n to determine the noise levels on CZ and Cm ')
  fprintf('\n for use in the model structure determination. ')
  fprintf('\n\n Press any key to continue ...'),pause,
  fprintf('\n\n\n CZ noise: '),
  [CZs,fcoZ,rrZ,snrZ] = smoo(CZf,t,3,1,-1);
  fprintf('\n Cm noise: '),
  [Cms,fcom,rrm,snrm] = smoo(Cmf,t,3,1,-1);
%
%  Use 5-sigma for the noise level that defines
%  the threshold for model term inclusion.  
%  Values computed here are noise variances, 
%  chosen high so that only highly significant
%  model terms are selected. 
%
  sig2Z=5*5*rrZ;
  sig2m=5*5*rrm;
%
%  Identify a local surface model using the data collected 
%  from the simulation database.  
%
  fprintf('\n Identify a local response surface model ')
  fprintf('\n based on the data collected systematically from ')
  fprintf('\n the simulation database.  The SIDPAC modeling ')
  fprintf('\n program mof.m will be run in automatic mode ')
  fprintf('\n so that no user input is required.  Only ')
  fprintf('\n longitudinal CZ and Cm coefficients ')
  fprintf('\n are considered for this demonstration. ')
  fprintf('\n\n Press any key to continue ...'),pause,
%
  nord=[2,2,2];
  maxord=4;
  [yZ,pZ,ipZ,crbZ,pseZ,xpZ] = mof(xc,CZ,nord,maxord,sig2Z,1);
  serrZ=sqrt(diag(crbZ));
  fprintf('\n\n Z force coefficient response surface model: ')
  model_disp(pZ,serrZ,ipZ,xnames);
  fprintf('\n Press any key to continue ...'),pause,
%
  [ym,pm,ipm,crbm,psem,xpm] = mof(xc,Cm,nord,maxord,sig2m,1);
  serrm=sqrt(diag(crbm));
  fprintf('\n\n Pitching moment coefficient response surface model: ')
  model_disp(pm,serrm,ipm,xnames);
  fprintf('\n Press any key to continue ...'),pause,
%
%  Check the flight data prediction using the simulation database.
%
  fprintf('\n\n\n Using the model just identified from ')
  fprintf('\n the simulation database, check the ')
  fprintf('\n the flight data prediction.  If this ')
  fprintf('\n prediction is adequate, the simulation ')
  fprintf('\n database need not be updated. ')
  fprintf('\n\n Press any key to continue ...'),pause,
end  %  irun if statement
%
%  Generate the aerodynamic coefficient predictions 
%  based on the unaltered simulation database. 
%
[CZfp,xZf]=comfun(xfc,pZ,ipZ);
[Cmfp,xmf]=comfun(xfc,pm,ipm);
%
%  Plot the flight data prediction based on the model 
%  identified from the unaltered simulation database. 
%
sid_plot_setup,
set(gcf,'Position',[0.1167 0.1689 0.8771 0.6711]),
set(gcf,'Name','Simulation Database Prediction'),
subplot(2,2,1),plot(t,[CZf,CZfp],'LineWidth',1.5),grid on,
ylabel('CZ'),legend('Flight Data','Simulation Prediction',0),title('CZ Prediction without Flight Update','FontSize',12),
subplot(2,2,3),plot(t,CZfp-CZf,'LineWidth',1.5),grid on,
ylabel('CZ prediction error'),xlabel('time (s)'),
%
subplot(2,2,2),plot(t,[Cmf,Cmfp],'LineWidth',1.5),grid on,
ylabel('Cm'),legend('Flight Data','Simulation Prediction',0),title('Cm Prediction without Flight Update','FontSize',12),
subplot(2,2,4),plot(t,Cmfp-Cmf,'LineWidth',1.5),grid on,
ylabel('Cm prediction error'),xlabel('time (s)'),
%
fprintf('\n\n\n The figure shows the comparison of ')
fprintf('\n flight data with predictions ')
fprintf('\n based on the unaltered simulation database. ')
fprintf('\n There are obvious prediction errors, as expected, ')
fprintf('\n so the simulation database must be updated. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Compute lift and pitching moment coefficient model parameter 
%  estimate updates in the time domain, based on flight data.  
%
%
%  CZ
%
fprintf('\n\n For the Z force coefficient, ')
fprintf('\n compute the model parameter estimates ')
fprintf('\n based on prior information from the ')
fprintf('\n simulation database response surface ')
fprintf('\n modeling combined with the flight data, ')
fprintf('\n and from the flight data alone. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Generate prior information covariance matrix.  
%  No prior information for the constant term, 
%  so that the mean value can be effectively removed. 
%
crb0Z=1.0e+08*eye(length(ipZ));
for j=1:length(ipZ)
  if ipZ(j)~=0
    crb0Z(j,j)=serrZ(j)*serrZ(j); 
  end
end
%
%  Time-domain update.
%
[yZu,pZu,crbZu,s2Zu]=lesq(xZf,CZf,[],pZ,crb0Z);
serrZu=sqrt(diag(crbZu));
%
%  Model parameter estimates based on flight data alone.
%
[yZf,pZf,crbZf,s2Zf]=lesq(xZf,CZf);
serrZf=sqrt(diag(crbZf));
%
%  Present the flight-updated modeling results.
%
fprintf('\n\n                         Model Parameter Estimates  ')
fprintf('\n\n       Database               Flight-Updated              Flight')
fprintf('\n      ----------              --------------              ------ ')
for j=1:length(pZ),
  fprintf('\n  %7.3f  +/- %6.3f      %7.3f  +/- %6.3f      %7.3f  +/- %6.3f ',...
          pZ(j),serrZ(j),pZu(j),serrZu(j),pZf(j),serrZf(j))
end
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Display full updated CZ model.
%
fprintf('\n\n Updated Z force coefficient response surface model: ')
model_disp(pZu,serrZu,ipZ,xnames);
%
clf;
set(gcf,'Position',[0.5396 0.2600 0.4528 0.6656]),
set(gcf,'Name','Z Force Coefficient Model'),
subplot(2,1,1),plot(t,[CZf,yZu],'LineWidth',1.5),grid on,
xlabel('time (s)'),ylabel('CZ'),legend('Flight Test Data','Flight-Updated Model',0),
subplot(2,1,2),plot(t,CZf-yZu,'LineWidth',1.5),grid on,
xlabel('time (s)'),ylabel('updated CZ residuals'),
%
fprintf('\n\n The modeling results and plots show that the ')
fprintf('\n the response surface model identified from ')
fprintf('\n the simulation database and updated using ')
fprintf('\n the time-domain update procedure has improved accuracy, ')
fprintf('\n but still does not adequately characterize the flight data. ')
fprintf('\n Therefore, additional model structure must be ')
fprintf('\n identified from the flight data.  ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Nonlinear terms in the time domain.
%
fprintf('\n\n First generate all candidate regressors ')
fprintf('\n in the time domain using centered flight data. ')
fprintf('\n Discard regressors already identified as part of the ')
fprintf('\n response surface modeling of the simulation database. ')
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Generate additional nonlinear candidate regressors. 
%
[xZn,xZnlab,ipZn] = reggen(xfc,2*ones(1,niv),2,1);
%
%  Discard any regressor already identified as 
%  part of each individual response surface model 
%  of the simulation database, including the 
%  constant regressor.
%
for j=1:length(ipZ),
  k=find(ipZn~=ipZ(j));
  ipZn=ipZn(k);
  xZn=xZn(:,k);
  xZnlab=xZnlab(k,:);
end
npZn=size(xZn,2);
%
%  Multivariate orthogonal function modeling. 
%
fprintf('\n\n Identify additional model structure ')
fprintf('\n for the CZ coefficient in the time ')
fprintf('\n domain from flight data, using mof.m. ')
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Additional model term selection applied only 
%  to the residuals from the previous updated model.  
%
[yZs,pZs,ipZs,crbZs,pseZs] = mof(xZn,CZf-yZu,ones(1,npZn),1,sig2Z,1);
serrZs=sqrt(diag(crbZs));
%
%  Discard the constant regressor if it has already
%  been identified as part of the response surface model 
%  of the simulation database.  
%
if ~isempty(find(ipZ==0,1))
  k=find(ipZs~=0);
  ipZs=ipZs(k);
end
%
%  Translate the indices for the selected additional regressors, 
%  and add those indices to those for the previous regressors. 
%
ipZnu=ipZ;
for j=1:length(ipZs),
  if ipZs(j)>0
    ipZnu=[ipZnu;ipZn(log10(ipZs(j))+1)];
  else
    ipZnu=[ipZnu;0];
  end
end
npZnu=length(ipZnu);
%
%  Append the selected nonlinear model terms 
%  to the regressor matrix identified from the 
%  response surface modeling of the simulation 
%  database, then re-do the time-domain update.   
%
fprintf('\n\n Append the selected additional regressors ')
fprintf('\n to the regressor matrix identified from the ')
fprintf('\n response surface modeling of the simulation ')
fprintf('\n database, then re-do the time-domain update. ')
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Assemble the selected regressors. 
%
[~,xZnu]=comfun(xfc,zeros(npZnu,1),ipZnu);
%
%  Response surface model terms have prior values and uncertainties,
%  but additional model structure terms to be identified from 
%  flight data do not.  
%
p0Z=zeros(size(xZnu,2),1);
p0Z(1:length(pZu))=pZu;
crb0Z=1.0e+08*eye(size(xZnu,2));
crb0Z([1:length(pZu)],[1:length(pZu)])=diag(serrZu.*serrZu);
[yZnu,pZnu,crbZnu]=lesq(xZnu,CZf,[],p0Z,crb0Z);
serrZnu=sqrt(diag(crbZnu));
%
%  Display full updated CZ model.
%
fprintf('\n\n Updated Z force coefficient response surface model: ')
model_disp(pZnu,serrZnu,ipZnu,xnames);
%
clf;
set(gcf,'Position',[0.5396 0.2600 0.4528 0.6656]),
set(gcf,'Name','Z Force Coefficient Model'),
subplot(2,1,1),plot(t,[CZf,yZnu],'LineWidth',1.5),grid on,
xlabel('time (s)'),ylabel('CZ'),legend('Flight Test Data','Flight-Updated Model',0),
subplot(2,1,2),plot(t,CZf-yZnu,'LineWidth',1.5),grid on,
xlabel('time (s)'),ylabel('updated CZ residuals'),
%
fprintf('\n\n With the additional model structure ')
fprintf('\n identified from flight data, the modeling ')
fprintf('\n results and plots show that the updated ')
fprintf('\n model is an excellent characterization ')
fprintf('\n of the flight data.  This demonstrates ')
fprintf('\n the time-domain update procedure with ')
fprintf('\n the capability for identifying additional ')
fprintf('\n nonlinear model terms, based on flight data. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%
%  Cm
%
fprintf('\n\n For the pitching moment coefficient, ')
fprintf('\n compute the model parameter estimates ')
fprintf('\n based on prior information from the ')
fprintf('\n simulation database response surface ')
fprintf('\n modeling combined with the flight data, ')
fprintf('\n and from the flight data alone. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Generate prior information covariance matrix.  
%  No prior information for the constant term, 
%  so that the mean value can be effectively removed. 
%
crb0m=1.0e+08*eye(length(ipm));
for j=1:length(ipm)
  if ipm(j)~=0
    crb0m(j,j)=serrm(j)*serrm(j); 
  end
end
%
%  Time-domain update.
%
[ymu,pmu,crbmu,s2mu]=lesq(xmf,Cmf,[],pm,crb0m);
serrmu=sqrt(diag(crbmu));
%
%  Model parameter estimates based on flight data alone.
%
[ymf,pmf,crbmf,s2mf]=lesq(xmf,Cmf);
serrmf=sqrt(diag(crbmf));
%
%  Present the flight-updated modeling results.
%
fprintf('\n\n                         Model Parameter Estimates  ')
fprintf('\n\n       Database               Flight-Updated              Flight')
fprintf('\n      ----------              --------------              ------ ')
for j=1:length(pm),
  fprintf('\n  %7.3f  +/- %6.3f      %7.3f  +/- %6.3f      %7.3f  +/- %6.3f ',...
          pm(j),serrm(j),pmu(j),serrmu(j),pmf(j),serrmf(j))
end
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Display full updated Cm model.
%
fprintf('\n\n Updated pitching moment coefficient response surface model: ')
model_disp(pmu,serrmu,ipm,xnames);
%
clf;
set(gcf,'Position',[0.5396 0.2600 0.4528 0.6656]),
set(gcf,'Name','Pitching Moment Coefficient Model'),
subplot(2,1,1),plot(t,[Cmf,ymu],'LineWidth',1.5),grid on,
xlabel('time (s)'),ylabel('Cm'),legend('Flight Test Data','Flight-Updated Model',0),
subplot(2,1,2),plot(t,Cmf-ymu,'LineWidth',1.5),grid on,
xlabel('time (s)'),ylabel('updated Cm residuals'),
%
fprintf('\n\n The modeling results and plots show that the ')
fprintf('\n the response surface model identified from ')
fprintf('\n the simulation database and updated using ')
fprintf('\n the time-domain update procedure has improved accuracy, ')
fprintf('\n but still does not adequately characterize the flight data. ')
fprintf('\n Therefore, additional model structure must be ')
fprintf('\n identified from the flight data.  ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Nonlinear terms in the time domain.
%
fprintf('\n\n First generate all candidate regressors ')
fprintf('\n in the time domain using centered flight data. ')
fprintf('\n Discard regressors already identified as part of the ')
fprintf('\n response surface modeling of the simulation database. ')
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Generate additional nonlinear candidate regressors. 
%
[xmn,xmnlab,ipmn] = reggen(xfc,2*ones(1,niv),2,1);
%
%  Discard any regressor already identified as 
%  part of each individual response surface model 
%  of the simulation database, including the 
%  constant regressor.
%
for j=1:length(ipm),
  k=find(ipmn~=ipm(j));
  ipmn=ipmn(k);
  xmn=xmn(:,k);
  xmnlab=xmnlab(k,:);
end
npmn=size(xmn,2);
%
%  Multivariate orthogonal function modeling. 
%
fprintf('\n\n Identify additional model structure ')
fprintf('\n for the Cm coefficient in the time ')
fprintf('\n domain from flight data, using mof.m. ')
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Additional model term selection applied only 
%  to the residuals from the previous updated model.  
%
[yms,pms,ipms,crbms,psems] = mof(xmn,Cmf-ymu,ones(1,npmn),1,sig2m,1);
serrms=sqrt(diag(crbms));
%
%  Discard the constant regressor if it has already
%  been identified as part of the response surface model 
%  of the simulation database.  
%
if ~isempty(find(ipm==0,1))
  k=find(ipms~=0);
  ipms=ipms(k);
end
%
%  Translate the indices for the selected additional regressors, 
%  and add those indices to those for the previous regressors. 
%
ipmnu=ipm;
for j=1:length(ipms),
  if ipms(j)>0
    ipmnu=[ipmnu;ipmn(log10(ipms(j))+1)];
  else
    ipmnu=[ipmnu;0];
  end
end
npmnu=length(ipmnu);
%
%  Append the selected nonlinear model terms 
%  to the regressor matrix identified from the 
%  response surface modeling of the simulation 
%  database, then re-do the time-domain update.   
%
fprintf('\n\n Append the selected additional regressors ')
fprintf('\n to the regressor matrix identified from the ')
fprintf('\n response surface modeling of the simulation ')
fprintf('\n database, then re-do the time-domain update. ')
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Assemble the selected regressors. 
%
[~,xmnu]=comfun(xfc,zeros(npmnu,1),ipmnu);
%
%  Response surface model terms have prior values and uncertainties,
%  but additional model structure terms to be identified from 
%  flight data do not.  
%
p0m=zeros(size(xmnu,2),1);
p0m(1:length(pmu))=pmu;
crb0m=1.0e+08*eye(size(xmnu,2));
crb0m([1:length(pmu)],[1:length(pmu)])=diag(serrmu.*serrmu);
[ymnu,pmnu,crbmnu]=lesq(xmnu,Cmf,[],p0m,crb0m);
serrmnu=sqrt(diag(crbmnu));
%
%  Display full updated Cm model.
%
fprintf('\n\n Updated pitching moment coefficient response surface model: ')
model_disp(pmnu,serrmnu,ipmnu,xnames);
%
clf;
set(gcf,'Position',[0.5396 0.2600 0.4528 0.6656]),
set(gcf,'Name','Pitching Moment Coefficient Model'),
subplot(2,1,1),plot(t,[Cmf,ymnu],'LineWidth',1.5),grid on,
xlabel('time (s)'),ylabel('Cm'),legend('Flight Test Data','Flight-Updated Model',0),
subplot(2,1,2),plot(t,Cmf-ymnu,'LineWidth',1.5),grid on,
xlabel('time (s)'),ylabel('updated Cm residuals'),
%
fprintf('\n\n With the additional model structure ')
fprintf('\n identified from flight data, the modeling ')
fprintf('\n results and plots show that the updated ')
fprintf('\n model is an excellent characterization ')
fprintf('\n of the flight data.  This demonstrates ')
fprintf('\n the time-domain update procedure with ')
fprintf('\n the capability for identifying additional ')
fprintf('\n nonlinear model terms, based on flight data. ')
%
%  Save modeling results.
%
save 'f16_nl_update_results.mat'
%
fprintf('\n\n\n End of Demonstration \n\n')
return
