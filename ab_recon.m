function [alpha,beta,u,v,w,x0,uf] = ab_recon(fdata,t,leom)
%
%  AB_RECON  Computes reconstructed air flow angle data.
%
%  Usage: [alpha,beta,u,v,w,x0,uf] = ab_recon(fdata,t,leom);
%
%  Description:
%
%    Integrates kinematic equations to obtain reconstructed
%    air flow angle data from body-axis translational 
%    accelerations, body-axis angular rates, airspeed, 
%    and Euler angles. 
%
%  Input:
%
%    fdata = flight test data array in standard configuration.
%        t = time vector, s.
%     leom = kinematic equations of motion flag:
%            = 0 for wind-axes kinematic equations (default).
%            = 1 for body-axis kinematic equations.
%
%  Output:
%
%    alpha = reconstructed angle of attack, deg.
%     beta = reconstructed sideslip angle, deg.
%        u = reconstructed x body-axis velocity component, ft/s.
%        v = reconstructed y body-axis velocity component, ft/s.
%        w = reconstructed z body-axis velocity component, ft/s.
%       x0 = initial state estimate:
%            = [beta0,alpha0]' deg for leom = 0 (default).
%            = [u0,v0,w0]' ft/s  for leom = 1. 
%       uf = filtered measurements used as inputs for data reconstruction.
%

%
%    Calls:
%      dtfsim.m
%      rk4.m
%      air_deq.m
%      ab_deq.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      19 Oct 2009 - Created and debugged, EAM.
%      22 Jan 2010 - Added call to dtfsim.m to detrend rates 
%                    prior to air flow angle reconstruction, EAM.
%      25 Jan 2010 - Added initial state output, EAM.
%      29 Aug 2018 - Updated and made consistent with other SIDPAC programs, EAM.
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
npts=size(fdata,1);
if nargin < 2 || isempty(t)
  t=fdata(:,1);
  t=t-t(1)*ones(npts,1);
end
if nargin < 3 || isempty(leom)
  leom=0;
end
%
%  Constants.
%
d2r=pi/180;
g=32.174;
dt=1/round(1/(t(2)-t(1)));
%
%  Initial conditions.
%
%  Use the average value of ax and az 
%  in g over the first ttrim seconds
%  to compute the initial conditions.
%  This works for a level trim condition only. 
%
ttrim=0.5;
axo=mean(fdata([1:round(ttrim/dt)],11));
azo=mean(fdata([1:round(ttrim/dt)],13));
%
%  alpha0 = asin(axo)
%
%  sin(alpha0) =  axo
%  cos(alpha0) = -azo
%
u0=-azo*fdata(1,2);
v0=0;
w0=axo*fdata(1,2);
%
beta0=0;
alpha0=asin(axo);
%
%  Use initial measured values.
%
% beta0=fdata(1,3)*d2r;
% alpha0=fdata(1,4)*d2r;
%
% u0=fdata(1,2)*cos(alpha0)*cos(beta0);
% v0=fdata(1,2)*sin(beta0);
% w0=fdata(1,2)*sin(alpha0)*cos(beta0);
%
c=0;
%
%  Data reconstruction.
%
%  Kinematic equation inputs.
%
gv=g*cos(fdata(:,9)*d2r).*sin(fdata(:,8)*d2r);
gw=g*cos(fdata(:,9)*d2r).*cos(fdata(:,8)*d2r);
uf=[fdata(:,[11:13])*g,fdata(:,[5:7])*d2r,fdata(:,[8:10])*d2r,...
    fdata(:,2),(gv+g*fdata(:,12))./fdata(:,2),(gw+g*fdata(:,13))./fdata(:,2)];
%
%  Reduce drift by using high-pass filtered angular rates.  
%
%  Fourth-order high-pass butterworth filter coefficients.
%
%  This filter design has a cut-off frequency of 1/(2*T) Hz,
%  where T is the time record length.  This removes biases
%  and drift.  The half cycle time for the highest filtered 
%  frequency is T seconds, so the maximum filtered frequency 
%  is 1/(2*T) Hz.  Equivalently, the half-power point is at 
%  1/(2*T) Hz, or gain = 0.707 at 1/(2*T) Hz.
%
% fc=1/max(t);
% fc=1/(20*(max(t)-min(t)));
% fn=1/(2*dt);
% ford=4;
% [b,a]=butter(ford,fc/fn,'high');
% uf(:,[4,5,6])=dtfsim(b,a,uf(:,[4,5,6])-ones(npts,1)*uf(1,[4,5,6]));
%
%  Subtract the mean value of the rates for the first ttrm seconds 
%  of trim to reduce the drift in the data reconstructions.
%
% ttrm=0.2;
% uf(:,[4:6])=uf(:,[4:6])-ones(npts,1)*mean(uf([1:round(ttrm/dt)],[4:6]));
%
%  Subtract the initial value of the rates 
%  to reduce the drift in the data reconstructions.
%
% uf(:,[4:6])=uf(:,[4:6])-ones(npts,1)*uf(1,[4:6]);
%
%  Body-axis velocity reconstruction.
%
if leom==1
%
%  Integrate the body-axis kinematic equations.
%
  x0=[u0,v0,w0]';
  x=rk4('air_deq',uf,t,x0,c);
  u=x(:,1);
  v=x(:,2);
  w=x(:,3);
%
%  Compute re-constructed air flow angles.
%
%  Sideslip angle.
%
%  If measured airspeed is available, better 
%  to use that rather than reconstructed u. 
%
%   beta=asin(v./fdata(:,2))/d2r;
%   beta=asin(v./sqrt(u.*u+v.*v+w.*w))/d2r;
%
%  Flank angle.
%
%   beta=atan2(v,fdata(:,2))/d2r;
  beta=atan2(v,u)/d2r;
%
%  Angle of attack.
%
%  alpha=atan2(w,fdata(:,2))/d2r;
  alpha=atan2(w,u)/d2r;
else
%
%  Integrate the linearized wind-axis kinematic equations.
%
  x0=[beta0;alpha0];
  x=rk4('ab_deq',uf,t,x0,c);
%
%  Compute re-constructed body-axis velocities.
%
  u=fdata(:,2).*cos(x(:,2)).*cos(x(:,1));
  v=fdata(:,2).*sin(x(:,1));
  w=fdata(:,2).*sin(x(:,2)).*cos(x(:,1));
%
%  Output air flow angles in deg.
%
  beta=x(:,1)/d2r;
  alpha=x(:,2)/d2r;
  x0=x0/d2r;
end
return
