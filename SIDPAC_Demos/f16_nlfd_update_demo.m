%
%  F16_NLFD_UPDATE_DEMO  Demonstrates frequency-domain updating using the F-16 nonlinear simulation.
%
%  Usage: f16_nlfd_update_demo;
%
%  Description:
%
%    Demonstrates frequency-domain nonlinear aerodynamic 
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
%      lsmep.m
%      fint.m
%      lesq.m
%      reggen.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      25 Apr 2010 - Created and debugged, EAM.
%      24 Mar 2018 - Updated and improved, EAM.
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
%  Compute non-dimentional force and moment coefficients from the flight data.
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
  vis_gui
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
  fprintf('\n\n\n Identify a local response surface model ')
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
  fprintf('\n the flight test data prediction.  If this ')
  fprintf('\n prediction is adequate, the simulation ')
  fprintf('\n database need not be updated. ')
  fprintf('\n\n Press any key to continue ...'),pause,
end  %  irun if statement
%
%  Omit the bias parameter for the frequency-domain update.
%  First order the indices, then use only the non-zero indices.
%  Suffix z indicates centered regressors with the 
%  bias term omitted from the model.  
%
[ipZz,indxZ]=sort(ipZ);
indxZz=indxZ(find(ipZz~=0));
ipZz=ipZ(indxZz);
pZz=pZ(indxZz);
npZz=length(pZz);
serrZz=serrZ(indxZz);
%
[ipmz,indxm]=sort(ipm);
indxmz=indxm(find(ipmz~=0));
ipmz=ipm(indxmz);
pmz=pm(indxmz);
npmz=length(pmz);
serrmz=serrm(indxmz);
%
%  Re-order the simulation database response surface 
%  model parameters, with bias term last.  
%
pZ=[pZz;pZ(find(ipZ==0))];
serrZ=[serrZz;serrZ(find(ipZ==0))];
ipZ=[ipZz;0];
%
pm=[pmz;pm(find(ipm==0))];
serrm=[serrmz;serrm(find(ipm==0))];
ipm=[ipmz;0];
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
fprintf('\n flight test data with predictions ')
fprintf('\n based on the unaltered simulation database. ')
fprintf('\n There are obvious prediction errors, as expected, ')
fprintf('\n so the simulation database must be updated. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Compute lift and pitching moment coefficient model parameter 
%  estimate updates in the frequency domain, based on flight test data.  
%
%  CZ
%
fprintf('\n\n For the Z force coefficient, ')
fprintf('\n compute the model parameter estimates ')
fprintf('\n based on prior information from the ')
fprintf('\n simulation database response surface ')
fprintf('\n modeling combined with the flight data, ')
fprintf('\n and from the flight data alone. ')
fprintf('\n This part of the model updating is done ')
fprintf('\n in the frequency domain.  Then the bias ')
fprintf('\n term is updated in the time domain. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Frequencies for data analysis in the frequency domain.
%
f=[0.1:0.04:2]';
w=2*pi*f;
nw=length(w);
%
%  Transform data into the frequency domain.
%
%  Do not use the bias term in the frequency domain.  
%  The bias term has been arranged as the last column
%  in each time-domain regressor matrix.  
%
%  Remove the bias from the dependent variable 
%  and the regressors prior to Fourier transformation 
%  by smoothing the endpoints, then subtracting. 
%
xZfz=lsmep(xZf(:,[1:npZz]));
xZfz=xZfz - ones(npts,1)*xZfz(1,:);
XZ=fint(xZfz,t,w);
%
CZfz=lsmep(CZf);
CZfz=CZfz - CZfz(1);
ZZ=fint(CZfz,t,w);
%
%  Frequency-domain update.
%
[YZu,pZu,crbZu,s2Zu]=lesq(XZ,ZZ,[],pZz,diag(serrZz));
serrZu=sqrt(diag(crbZu));
%
%  Compute the model output in the time domain. 
%
yZu=xZfz*pZu;
%
%  Time-domain bias estimate for flight updated model. 
%
[YZbu,pZbu,crbZbu]=lesq(ones(npts,1),CZf-yZu);
% CZb=ones(npts,1)\(CZf-yZu);
% fprintf('\n\n Time-domain CZ bias estimate = %7.3f  +/-%6.3f \n',pZb,sqrt(crbZb))
%
%  Model parameter estimates based on flight data alone.
%
[YZf,pZf,crbZf,s2Zf]=lesq(XZ,ZZ);
serrZf=sqrt(diag(crbZf));
%
%  Compute the model output in the time domain. 
%
yZf=xZfz*pZf;
%
%  Time-domain bias estimate for flight data alone.
%
[YZbf,pZbf,crbZbf]=lesq(ones(npts,1),CZf-yZf);
%
%  Add bias estimate to parameter estimates for the other model terms.
%
pZu=[pZu;pZbu];
serrZu=[serrZu;sqrt(crbZbu)];
pZf=[pZf;pZbf];
serrZf=[serrZf;sqrt(crbZbf)];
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
fprintf('\n\n Time-domain CZ bias update = %7.3f ',pZu(length(pZ))-pZ(length(pZ))),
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
subplot(2,1,1),plot(t,[CZf,yZu+pZbu],'LineWidth',1.5),grid on,
xlabel('time (s)'),ylabel('CZ'),legend('Flight Test Data','Flight-Updated Model',0),
subplot(2,1,2),plot(t,CZf-yZu-pZbu,'LineWidth',1.5),grid on,
xlabel('time (s)'),ylabel('updated CZ residuals'),
%
fprintf('\n\n For this coefficient, the modeling ')
fprintf('\n results and plots show that the ')
fprintf('\n the response surface model identified from ')
fprintf('\n the simulation database and updated using ')
fprintf('\n the frequency-domain update procedure does not ')
fprintf('\n adequately characterize the flight data. ')
fprintf('\n Therefore, additional model structure must be ')
fprintf('\n identified from the flight data.  ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Nonlinearity must be applied in the time domain.
%
fprintf('\n\n First generate all candidate regressors ')
fprintf('\n in the time domain using centered flight data. ')
fprintf('\n This must be done because nonlinear regressors ')
fprintf('\n cannot be assembled directly in the frequency domain. ')
fprintf('\n Discard regressors already identified as part of the ')
fprintf('\n response surface modeling of the simulation database. ')
fprintf('\n\n Press any key to continue ... '),pause,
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
%  Transform nonlinear regressors from the time domain
%  into the frequency domain.
%
fprintf('\n\n Now transform the time-domain candidate nonlinear ')
fprintf('\n regressors into the frequency domain and arrange the ')
fprintf('\n data for use in the model structure determination ')
fprintf('\n routine mof.m.  Use the residuals in the frequency ')
fprintf('\n domain to identify additional model structure. ')
XZN=fint(xZn,t,w);
%
%  Stack the real and imaginary parts 
%  of the complex vectors, in preparation
%  for model structure determination.
%
XZNs=[real(XZN);imag(XZN)];
ZZs=[real(ZZ-YZu);imag(ZZ-YZu)];
%
%  Multivariate orthogonal function modeling 
%  using complex regressors.  
%
fprintf('\n\n Identify additional model structure ')
fprintf('\n for the CZ coefficient in the frequency ')
fprintf('\n domain from flight data, using mof.m. ')
fprintf('\n\n Press any key to continue ... '),pause,
[YZs,pZs,ipZs,crbZs,pseZs] = mof(XZNs,ZZs,ones(1,npZn),1);
serrZs=sqrt(diag(crbZs));
%
%  Append the selected nonlinear model terms 
%  to the regressor matrix identified from the 
%  response surface modeling of the simulation 
%  database, then re-do the frequency-domain update.   
%
fprintf('\n\n Append the selected nonlinear model terms ')
fprintf('\n to the regressor matrix identified from the ')
fprintf('\n response surface modeling of the simulation ')
fprintf('\n database, then re-do the frequency-domain update. ')
fprintf('\n\n Press any key to continue ... '),pause,
%
%  For the frequency-domain update including 
%  additional identified model structure, 
%  selected nonlinear regressors in the frequency domain
%  are appended to the frequency-domain regressors 
%  identified previously during the response surface modeling.
%
XZnu=[XZ,XZN(:,log10(ipZs)+1)];
%
%  Response surface model terms have prior values and uncertainties,
%  but additional model structure terms to be identified from 
%  flight data do not.  
%
p0Z=zeros(size(XZnu,2),1);
p0Z(1:npZz)=pZz;
crb0Z=1.0e+08*eye(size(XZnu,2));
crb0Z([1:npZz],[1:npZz])=diag(serrZz);
[YZnu,pZnu,crbZnu]=lesq(XZnu,ZZ,[],p0Z,crb0Z);
serrZnu=sqrt(diag(crbZnu));
%
%  Compute the model output in the time domain. 
%
yZnu=[xZfz,xZn(:,log10(ipZs)+1)]*pZnu;
%
%  Time-domain bias estimate. 
%
[YZbnu,pZbnu,crbZbnu]=lesq(ones(npts,1),CZf-yZnu);
%
%  Add bias estimate to parameter estimates for the other model terms.
%
pZnu=[pZnu;pZbnu];
ipZnu=[ipZz;ipZn(log10(ipZs)+1);0];
serrZnu=[serrZnu;sqrt(diag(crbZbnu))];
%
%  Display full updated CZ model.
%
fprintf('\n\n Updated Z force coefficient response surface model: ')
model_disp(pZnu,serrZnu,ipZnu,xnames);
%
clf;
set(gcf,'Position',[0.5396 0.2600 0.4528 0.6656]),
set(gcf,'Name','Z Force Coefficient Model'),
subplot(2,1,1),plot(t,[CZf,yZnu+pZbnu],'LineWidth',1.5),grid on,
xlabel('time (s)'),ylabel('CZ'),legend('Flight Test Data','Flight-Updated Model',0),
subplot(2,1,2),plot(t,CZf-yZnu-pZbnu,'LineWidth',1.5),grid on,
xlabel('time (s)'),ylabel('updated CZ residuals'),
%
fprintf('\n\n With the additional model structure ')
fprintf('\n identified from flight data, the modeling ')
fprintf('\n results and plots show that the updated ')
fprintf('\n model is an excellent characterization ')
fprintf('\n of the flight data.  This demonstrates ')
fprintf('\n the frequency-domain update procedure with ')
fprintf('\n the capability for identifying additional ')
fprintf('\n nonlinear model terms in the frequency ')
fprintf('\n domain, based on flight data. ')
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
fprintf('\n This part of the model updating is done ')
fprintf('\n in the frequency domain.  Then the bias ')
fprintf('\n term is updated in the time domain. ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Frequencies for data analysis in the frequency domain.
%
f=[0.1:0.04:2]';
w=2*pi*f;
nw=length(w);
%
%  Transform data into the frequency domain.
%
%  Do not use the bias term in the frequency domain.  
%  The bias term has been arranged as the last column
%  in each time-domain regressor matrix.  
%
%  Remove the bias from the dependent variable 
%  and the regressors prior to Fourier transformation 
%  by smoothing the endpoints, then subtracting. 
%
xmfz=lsmep(xmf(:,[1:npmz]));
xmfz=xmfz - ones(npts,1)*xmfz(1,:);
Xm=fint(xmfz,t,w);
%
Cmfz=lsmep(Cmf);
Cmfz=Cmfz - Cmfz(1);
Zm=fint(Cmfz,t,w);
%
%  Frequency-domain update.
%
[Ymu,pmu,crbmu,s2mu]=lesq(Xm,Zm,[],pmz,diag(serrmz));
serrmu=sqrt(diag(crbmu));
%
%  Compute the model output in the time domain. 
%
ymu=xmfz*pmu;
%
%  Time-domain bias estimate for flight updated model. 
%
[Ymbu,pmbu,crbmbu]=lesq(ones(npts,1),Cmf-ymu);
% Cmb=ones(npts,1)\(Cmf-ymu);
% fprintf('\n\n Time-domain Cm bias estimate = %7.3f  +/-%6.3f \n',pmb,sqrt(crbmb))
%
%  Model parameter estimates based on flight data alone.
%
[Ymf,pmf,crbmf,s2mf]=lesq(Xm,Zm);
serrmf=sqrt(diag(crbmf));
%
%  Compute the model output in the time domain. 
%
ymf=xmfz*pmf;
%
%  Time-domain bias estimate for flight data alone.
%
[Ymbf,pmbf,crbmbf]=lesq(ones(npts,1),Cmf-ymf);
%
%  Add bias estimate to parameter estimates for the other model terms.
%
pmu=[pmu;pmbu];
serrmu=[serrmu;sqrt(crbmbu)];
pmf=[pmf;pmbf];
serrmf=[serrmf;sqrt(crbmbf)];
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
fprintf('\n\n Time-domain Cm bias update = %7.3f ',pmu(length(pm))-pm(length(pm))),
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
subplot(2,1,1),plot(t,[Cmf,ymu+pmbu],'LineWidth',1.5),grid on,
xlabel('time (s)'),ylabel('Cm'),legend('Flight Test Data','Flight-Updated Model',0),
subplot(2,1,2),plot(t,Cmf-ymu-pmbu,'LineWidth',1.5),grid on,
xlabel('time (s)'),ylabel('updated Cm residuals'),
%
fprintf('\n\n For this coefficient, the modeling ')
fprintf('\n results and plots show that the ')
fprintf('\n the response surface model identified from ')
fprintf('\n the simulation database and updated using ')
fprintf('\n the frequency-domain update procedure does not ')
fprintf('\n adequately characterize the flight data. ')
fprintf('\n Therefore, additional model structure must be ')
fprintf('\n identified from the flight data.  ')
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Nonlinearity must be applied in the time domain.
%
fprintf('\n\n First generate all candidate regressors ')
fprintf('\n in the time domain using centered flight data. ')
fprintf('\n This must be done because nonlinear regressors ')
fprintf('\n cannot be assembled directly in the frequency domain. ')
fprintf('\n Discard regressors already identified as part of the ')
fprintf('\n response surface modeling of the simulation database. ')
fprintf('\n\n Press any key to continue ... '),pause,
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
%  Transform nonlinear regressors from the time domain
%  into the frequency domain.
%
fprintf('\n\n Now transform the time-domain candidate nonlinear ')
fprintf('\n regressors into the frequency domain and arrange the ')
fprintf('\n data for use in the model structure determination ')
fprintf('\n routine mof.m.  Use the residuals in the frequency ')
fprintf('\n domain to identify additional model structure. ')
XmN=fint(xmn,t,w);
%
%  Stack the real and imaginary parts 
%  of the complex vectors, in preparation
%  for model structure determination.
%
XmNs=[real(XmN);imag(XmN)];
Zms=[real(Zm-Ymu);imag(Zm-Ymu)];
%
%  Multivariate orthogonal function modeling 
%  using complex regressors.  
%
fprintf('\n\n Identify additional model structure ')
fprintf('\n for the Cm coefficient in the frequency ')
fprintf('\n domain from flight data, using mof.m. ')
fprintf('\n\n Press any key to continue ... '),pause,
[Yms,pms,ipms,crbms,psems] = mof(XmNs,Zms,ones(1,npmn),1);
serrms=sqrt(diag(crbms));
%
%  Append the selected nonlinear model terms 
%  to the regressor matrix identified from the 
%  response surface modeling of the simulation 
%  database, then re-do the frequency-domain update.   
%
fprintf('\n\n Append the selected nonlinear model terms ')
fprintf('\n to the regressor matrix identified from the ')
fprintf('\n response surface modeling of the simulation ')
fprintf('\n database, then re-do the frequency-domain update. ')
fprintf('\n\n Press any key to continue ... '),pause,
%
%  For the frequency-domain update including 
%  additional identified model structure, 
%  selected nonlinear regressors in the frequency domain
%  are appended to the frequency-domain regressors 
%  identified previously during the response surface modeling.
%
Xmnu=[Xm,XmN(:,log10(ipms)+1)];
%
%  Response surface model terms have prior values and uncertainties,
%  but additional model structure terms to be identified from 
%  flight data do not.  
%
p0m=zeros(size(Xmnu,2),1);
p0m(1:npmz)=pmz;
crb0m=1.0e+08*eye(size(Xmnu,2));
crb0m([1:npmz],[1:npmz])=diag(serrmz);
[Ymnu,pmnu,crbmnu]=lesq(Xmnu,Zm,[],p0m,crb0m);
serrmnu=sqrt(diag(crbmnu));
%
%  Compute the model output in the time domain. 
%
ymnu=[xmfz,xmn(:,log10(ipms)+1)]*pmnu;
%
%  Time-domain bias estimate. 
%
[Ymbnu,pmbnu,crbmbnu]=lesq(ones(npts,1),Cmf-ymnu);
%
%  Add bias estimate to parameter estimates for the other model terms.
%
pmnu=[pmnu;pmbnu];
ipmnu=[ipmz;ipmn(log10(ipms)+1);0];
serrmnu=[serrmnu;sqrt(diag(crbmbnu))];
%
%  Display full updated Cm model.
%
fprintf('\n\n Updated pitching moment coefficient response surface model: ')
model_disp(pmnu,serrmnu,ipmnu,xnames);
%
clf;
set(gcf,'Position',[0.5396 0.2600 0.4528 0.6656]),
set(gcf,'Name','Pitching Moment Coefficient Model'),
subplot(2,1,1),plot(t,[Cmf,ymnu+pmbnu],'LineWidth',1.5),grid on,
xlabel('time (s)'),ylabel('Cm'),legend('Flight Test Data','Flight-Updated Model',0),
subplot(2,1,2),plot(t,Cmf-ymnu-pmbnu,'LineWidth',1.5),grid on,
xlabel('time (s)'),ylabel('updated Cm residuals'),
%
fprintf('\n\n With the additional model structure ')
fprintf('\n identified from flight data, the modeling ')
fprintf('\n results and plots show that the updated ')
fprintf('\n model is an excellent characterization ')
fprintf('\n of the flight data.  This demonstrates ')
fprintf('\n the frequency-domain update procedure with ')
fprintf('\n the capability for identifying additional ')
fprintf('\n nonlinear model terms in the frequency ')
fprintf('\n domain, based on flight data. ')
%
%  Save modeling results.
%
save 'f16_nlfd_update_results.mat'
%
fprintf('\n\n\n End of Demonstration \n\n')
return
