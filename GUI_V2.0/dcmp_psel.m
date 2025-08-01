function cc = dcmp_psel(fdata,runopt,p0c,ipc,ims,imo,x0c,pclab)
%
%  DCMP_PSEL  Implements settings for data compatibility analysis.  
%
%  Usage: cc = dcmp_psel(fdata,runopt,p0c,ipc,ims,imo,x0c,pclab);
%
%  Description:
%
%    Initializes and selects the states, outputs, 
%    and instrumentation error parameters to be estimated 
%    for data compatibility analysis.  
%
%  Input:
%    
%   fdata = flight data array in standard configuration.
%  runopt = kinematics flag (optional):
%           = 1 for longitudinal kinematics (default)
%           = 2 for lateral kinematics
%           = 3 for combined longitudinal and lateral kinematics
%     p0c = initial values for the estimated instrumentation 
%           error parameter vector pc (optional).  
%     ipc = index vector indicating which parameters 
%           are to be estimated (optional).  
%     ims = index vector indicating which states 
%           will use measured values (optional).
%     imo = index vector indicating which model outputs
%           will be calculated (optional).
%     x0c = initial state vector.
%   pclab = labels for the model parameters.
%
%  Output:
%
%      cc = cell structure:
%           cc.p0c    = p0c    = vector of initial parameter values.
%           cc.ipc    = ipc    = index vector to select estimated parameters.
%           cc.ims    = ims    = index vector to select measured states.
%           cc.imo    = imo    = index vector to select model outputs.
%           cc.x0c    = x0c    = initial state vector.
%           cc.fdata  = fdata  = standard array of measured flight data, 
%                                geometry, and mass/inertia properties.  
%           cc.pclab  = pclab  = labels for the parameters.
%

%
%    Calls:
%      lsmep.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      28 Oct 2000 - Created and debugged, EAM.
%      30 Dec 2005 - Converted the script to a function,
%                    added lat, lon, and combined options, EAM.
%      21 Mar 2006 - Updated for consistency with nldyn_psel.m, EAM. 
%      03 Apr 2006 - Added output biases, EAM.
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
%  Default values.
%
if nargin < 2 || isempty(runopt)
  runopt=1;
end
%
%  Initial values for the parameters.
%
%  p0c = [ax_bias,  ay_bias,   az_bias,  
%         p_bias,   q_bias,    r_bias, 
%         V_scf,    beta_scf,  alpha_scf, 
%         V_bias,   beta_bias, alpha_bias, 
%         phi_scf,  the_scf,   psi_scf,
%         phi_bias, the_bias,  psi_bias]
%
if nargin < 3 || isempty(p0c)
  p0c=[0,  0,  0,...
       0,  0,  0,...
       0,  0,  0,...
       0,  0,  0,...
       0,  0,  0,...
       0,  0,  0];
end
%
%  The number of parameters is np.
%
np=length(p0c);
%
%  ipc element = 1 to estimate the corresponding parameter.
%              = 0 to exclude the corresponding parameter from the estimation.
%
%  runopt = 1 for longitudinal kinematics
%         = 2 for lateral kinematics
%         = 3 for combined longitudinal and lateral kinematics
%
if nargin < 4 || isempty(ipc)
  if runopt==1
    ipc=[1,  0,  1,...
         0,  1,  0,...
         0,  0,  1,...
         0,  0,  0,...
         0,  1,  0,...
         0,  0,  0];
  elseif runopt==2
    ipc=[0,  1,  0,...
         1,  0,  1,...
         0,  1,  0,...
         0,  0,  0,...
         1,  0,  1,...
         0,  0,  0];
  else
    ipc=ones(1,np);
  end
end
%
%
%  ims = 1 to use measured values 
%          for the corresponding state.
%      = 0 to use computed model values 
%          for the corresponding state.  
%
if nargin < 5 || isempty(ims)
  if runopt==1
%    x = [ u,  v,  w, phi, the, psi]
    ims=[  0,  1,  0,   1,   0,   1];
  elseif runopt==2
    ims=[  1,  0,  1,   0,   1,   0];
  else
    ims=[  0,  0,  0,   0,   0,   0];
  end
end
%
%
%  imo = 1 to select the corresponding output
%          to be included in the model output.
%      = 0 to omit the corresponding output 
%          from the model output. 
%
if nargin < 6 || isempty(imo)
  if runopt==1
%    y = [ vt, beta, alpha, phi, the, psi]
    imo=[   1,    0,     1,   0,   1,   0];
  elseif runopt==2
    imo=[   0,    1,     0,   1,   0,   1];
  else
    imo=[   1,    1,     1,   1,   1,   1];
  end
end
%
%   x0c = initial state vector.  
%
%    x = [ u,  v,  w, phi, the, psi]
%
if nargin < 7 || isempty(x0c)
  d2r=pi/180;
  if norm(fdata(:,74))==0
    ca=cos(fdata(:,4)*d2r);
    cb=cos(fdata(:,3)*d2r);
    sa=sin(fdata(:,4)*d2r);
    sb=sin(fdata(:,3)*d2r);
    fdata(:,74)=fdata(:,2).*ca.*cb;
    fdata(:,75)=fdata(:,2).*sb;
    fdata(:,76)=fdata(:,2).*sa.*cb;
  end
  xs=lsmep([fdata(:,[74:76]),fdata(:,[8:10])*d2r]);
  x0c=xs(1,:)';
end
%
%  Labels for the instrumentation error parameters.
%
if nargin < 8 || isempty(pclab)
  pclab=[' ax bias  (ft/s2) ';...
         ' ay bias  (ft/s2) ';...
         ' az bias  (ft/s2) ';...
         '  p bias  (rad/s) ';...
         '  q bias  (rad/s) ';...
         '  r bias  (rad/s) ';...
         '  V scf           ';...
         '  beta scf        ';...
         '  alpha scf       ';...
         '  V  bias (ft/s)  ';...
         '  beta bias (rad) ';...
         '  alpha bias (rad)';...
         '  phi scf         ';...
         '  the scf         ';...
         '  psi scf         ';...
         '  phi bias (rad)  ';...
         '  the bias (rad)  ';...
         '  psi bias (rad)  '];
end
%
%     cc = cell structure:
%          cc.p0c    = p0c    = vector of initial parameter values.
%          cc.ipc    = ipc    = index vector to select estimated parameters.
%          cc.ims    = ims    = index vector to select measured states.
%          cc.imo    = imo    = index vector to select model outputs.
%          cc.x0c    = x0c    = initial state vector.
%          cc.fdata  = fdata  = standard array of measured flight data, 
%                               geometry, and mass/inertia properties.  
%          cc.pclab  = pclab  = labels for the parameters.
%
cc.p0c=p0c;
cc.ipc=ipc;
cc.ims=ims;
cc.imo=imo;
cc.x0c=x0c;
cc.fdata=fdata;
cc.pclab=pclab;
return
