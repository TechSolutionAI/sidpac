%
%  DCMP_CHK  Computes model outputs for data compatibility analysis.
%
%  Calling GUI: dcmp_gui.m
%
%  Usage: dcmp_chk;
%
%  Description:
%
%    Computes model outputs for data compatibility analysis.
%
%  Input:
%    
%    fdata = flight data matrix in standard configuration.
%        t = time vector.
%       cc = cell structure:
%            cc.p0c    = p0c    = vector of initial parameter values.
%            cc.ipc    = ipc    = index vector to select estimated parameters.
%            cc.ims    = ims    = index vector to select measured states.
%            cc.imo    = imo    = index vector to select model outputs.
%            cc.x0c    = x0c    = initial state vector.
%            cc.fdata  = fdata  = standard array of measured flight data, 
%                                 geometry, and mass/inertia properties.  
%            cc.pclab  = pclab  = labels for the parameters.
%
%  Output:
%
%       yc = data compatibility model output vector time history.
%       pc = estimated instrumentation error parameter vector.
%     crbc = estimated parameter covariance matrix.
%      rrc = discrete noise covariance matrix estimate.  
%

%
%    Calls:
%      lsmep.m
%      dcmp_psel.m
%      dcmp.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      22 Oct 2000 - Created and debugged, EAM.
%      28 Oct 2000 - Added general model structure capability, EAM.
%      29 Dec 2005 - Streamlined and updated code, EAM.
%      13 Nov 2007 - Changed dt calculation, EAM.
%      30 Oct 2009 - Replaced xsmep with lsmep, removed dt calculation, EAM.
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
%  Constants.
%
d2r=pi/180.;
g=32.174;
%
%  Get data from the MATLAB workspace.
%
t=evalin('base','t');
fdata=evalin('base','fdata');
%
%  Assemble the input and output data matrices.  
%
zc=[fdata(:,2),fdata(:,3)*d2r,fdata(:,4)*d2r,...
    fdata(:,8)*d2r,fdata(:,9)*d2r,fdata(:,10)*d2r];
uc=[fdata(:,11)*g,fdata(:,12)*g,fdata(:,13)*g,...
    fdata(:,5)*d2r,fdata(:,6)*d2r,fdata(:,7)*d2r];
%
%  Find smoothed initial states 
%  from the measurements.  
%
if norm(fdata(:,74))==0 && norm(fdata(:,2))>0
  fdata(:,74)=fdata(:,2).*cosd(fdata(:,3)).*cosd(fdata(:,4));
  fdata(:,75)=fdata(:,2).*sind(fdata(:,3));
  fdata(:,76)=fdata(:,2).*cosd(fdata(:,3)).*sind(fdata(:,4));
end
xsc=lsmep([fdata(:,[74:76]),fdata(:,[8:10])*d2r]);
x0c=xsc(1,:)';
%
%  Initialize the parameter vector and 
%  select the parameters to be estimated.  
%
if evalin('base','exist(''cc'',''var'') && isfield(cc,''runopt'')')
  cc=evalin('base','cc');
  runopt=cc.runopt;
  set(handles.lonlat_popup,'Value',runopt);
else
  runopt=get(handles.lonlat_popup,'Value');
  cc=dcmp_psel(fdata,runopt);
end
assignin('base','runopt',runopt);
%
%  Get run parameters from data structure cc.
%
p0c=cc.p0c;
ipc=cc.ipc;
pc=p0c(ipc==1);
%
%  Compute all data compatibility outputs,
%  but retain information about which 
%  model outputs should be used in the 
%  parameter estimation.  
%
imo=cc.imo;
cc.imo=ones(1,6);
yc=dcmp(pc,uc,t,x0c,cc);
cc.imo=imo;
%
%  Record results in the MATLAB workspace.
%
assignin('base','yc',yc);
assignin('base','pc',pc);
assignin('base','uc',uc);
assignin('base','x0c',x0c);
assignin('base','cc',cc);
assignin('base','zc',zc);
return
