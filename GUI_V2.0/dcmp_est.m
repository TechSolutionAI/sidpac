%
%  DCMP_EST  Estimate instrumentation error parameters using output error.  
%
%  Calling GUI: dcmp_gui.m
%
%  Usage: dcmp_est;
%
%  Description:
%
%    Estimates instrumentation error parameters using output error,
%    and computes model outputs for data compatibility analysis.  
%
%  Input:
%    
%    fdata = matrix of measured flight data in standard configuration.
%        t = time vector.
%
%  Output:
%
%       yc = data compatibility model output vector time history.
%       pc = estimated instrumentation error parameter vector.
%     crbc = estimated parameter covariance matrix.
%      rrc = discrete noise matrix estimate.
%       zc = matrix of measured output vectors for data compatibility analysis.
%       uc = matrix of measured input vectors for data compatibility analysis.
%      x0c = state vector initial condition for data compatibility analysis.
%      p0c = initial values for the estimated instrumentation 
%            error parameter vector pc.  
%      ipc = index vector indicating which instrumentation 
%            error parameters are to be estimated.  
%      ims = index vector indicating which states 
%            will use measured values.
%      imo = index vector indicating which model outputs
%            will be calculated.  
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

%
%    Calls:
%      lsmep.m
%      oe.m
%      dcmp.m
%      correl.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      22 Oct 2000 - Created and debugged, EAM.
%      28 Oct 2000 - Added general model structure capability, EAM.
%      30 Dec 2005 - Streamlined and updated code, EAM.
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
%  Initialization.
%
fprintf('\n\n Estimating instrumentation error parameters ...\n'),
%
%  Initialization.
%
d2r=pi/180.;
g=32.174;
%
%  Get data from the workspace.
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
%  Get run parameters from data structure cc.
%
cc=evalin('base','cc');
p0c=cc.p0c;
ipc=cc.ipc;
imo=cc.imo;
pclab=cc.pclab;
%
%  Start the output-error parameter estimation.
%
tic,
[yc,pc,crbc,rrc]=oe('dcmp',p0c(ipc==1),uc,t,x0c,cc,zc(:,imo==1));
toc,
corc=correl(crbc);
%
%  Compute all the model outputs, not just 
%  those used for the parameter estimation.
%
cc.imo=ones(1,6);
yc=dcmp(pc,uc,t,x0c,cc);
cc.imo=imo;
%
%  Print out the results.
%
fprintf('\n\n   Estimated Instrumentation Error Parameters:\n'),
fprintf('   -------------------------------------------\n'),
pcindx=find(ipc==1);
np=length(pcindx);
for j=1:np,
  fprintf('\n   %s = %7.4f  +/- %7.4f \n',...
          pclab(pcindx(j),:),pc(j),sqrt(diag(crbc(j,j)))),
end
fprintf('\n\n Done\n\n');
%
%  Record results in the MATLAB workspace.
%
assignin('base','yc',yc);
assignin('base','pc',pc);
assignin('base','crbc',crbc);
assignin('base','rrc',rrc);
assignin('base','corc',corc);
assignin('base','uc',uc);
assignin('base','x0c',x0c);
assignin('base','cc',cc);
assignin('base','zc',zc);
return
