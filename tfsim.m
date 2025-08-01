function [y,x] = tfsim(num,den,tau,u,t,x0,c,uopt,iopt)
%
%  TFSIM  Computes response from transfer function models.  
%
%  Usage: [y,x] = tfsim(num,den,tau,u,t,x0,c,uopt,iopt);
%
%  Description:
%
%    Finds the output time history for a model
%    specified in transfer function form:
%
%      Y = (num/den)*U*exp(-tau*s)
%
%    Initial state x0 = [y, dy/dt, ..., d(n-1)y/dt]'
%
%  Input:
%    
%    num = transfer function numerator.
%    den = transfer function denominator.
%    tau = input time delay.  
%      u = input time history.
%      t = time vector.
%     x0 = initial conditions = [y, dy/dt, ..., d(n-1)y/dt]' (optional).
%      c = vector or data structure of constants (optional).
%   uopt = input treatment flag (optional):
%          0 for zero order hold input (recommended for square wave inputs)
%          1 for linear interpolation input (default)
%   iopt = integrator flag (optional):
%          0 for second-order Runge-Kutta (default)
%          1 for fourth-order Runge-Kutta
%
%  Output:
%
%      y = output time history.
%      x = state time history.
%

%
%    Calls:
%      ulag.m
%      scf.m
%      lsims.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      07 Sep 1999 - Created and debugged, EAM.
%      26 Aug 2002 - Modified to use ocf.m and lsims.m, EAM.
%      29 Oct 2007 - Replaced ocf.m with scf.m, added x output
%                    so that x0 can be handled properly, EAM.  
%      13 Nov 2007 - Changed dt calculation, EAM.
%      04 Jan 2010 - Added integrator selection option, EAM.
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
npts=length(t);
dt=t(2)-t(1);
if nargin < 9 || isempty(iopt)
  iopt=0;
end
if nargin < 8 || isempty(uopt)
  uopt=1;
end
if nargin < 7 || isempty(c)
  c=0;
end
dord=length(den)-1;
if nargin < 6 || isempty(x0)
  x0=zeros(dord,1);
end
n=length(x0);
if dord~=n,
  error('Initial conditions incorrectly specified')
end
%
%  Compute input including time delay.  
%
ul=ulag(u,t,tau);
%
%  Convert the transfer function model to 
%  state-space canonical form.
%
[A,B,C,D]=scf(num,den);
%
%  Find the complete solution.
%
[y,x]=lsims(A,B,C,D,ul,t,x0,c,uopt,iopt);
return
