function [z,nse] = mkturb(vt,sig,t)
%
%  MKTURB  Generates turbulence time series using the Dryden spectrum.
%
%  Usage: [z,nse] = mkturb(vt,sig,t);
%
%  Description:
%
%    Generates 3-axis velocity turbulence time series 
%    by applying white noise to filters representing
%    the Dryden spectrum.  
%
%
%  Input:
%    
%     vt = true airspeed, ft/s.
%    sig = rms magnitude of the turbulence = [ug, vg, wg], ft/s.
%      t = time vector.
%
%
%  Output:
%
%      z = matrix of column vector turbulence time series, z = [ug, vg, wg].
%    nse = white Gaussian noise used to generate the turbulence.
%

%
%    Calls:
%      tfsim.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      04 Jan 2010 - Created and debugged, EAM.
%      16 Apr 2012 - Corrected to MIL-STD-1797A specifications, EAM.
%      02 Jul 2015 - Updated random number seed syntax, EAM.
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
%
%  Make all three components the same magnitude, 
%  if individual magnitudes are not specified.
%
if length(sig)~=3
  sig=sig(1)*ones(1,3);
end
%
%  Use mean airspeed.
%
if length(vt)~=1
  vt=mean(vt);
end
%
%  Generate a discrete white noise input vector.  
%
%  discrete noise variance = (continuous noise variance)/dt
%
s = RandStream.create('mt19937ar','seed',sum(100*clock));
if verLessThan('matlab','7.12')
  RandStream.setDefaultStream(s);
else
  RandStream.setGlobalStream(s);
end
nse=randn(npts,3)/sqrt(dt);
%
%  Set turbulence model parameters for mid to high altitude, 
%  using MIL-STD-1797A values.  
%
Lu=1000;
gu=Lu/vt;
Lv=1000;
gv=Lv/vt;
Lw=1000;
gw=Lw/vt;
%
%  Compute the output of the turbulence filters.  
%
z=zeros(npts,3);
%
%  Dryden model
%
numu=sqrt(2*gu/pi);
denu=[gu,1];
%
numv=sqrt(gv/pi)*[sqrt(3)*gv,1];
denv=conv([gv,1],[gv,1]);
%
numw=sqrt(gw/pi)*[sqrt(3)*gw,1];
denw=conv([gw,1],[gw,1]);
%
z(:,1)=sig(1)*tfsim(numu,denu,0,nse(:,1),t,zeros(length(denu)-1,1),0,1,1);
z(:,2)=sig(2)*tfsim(numv,denv,0,nse(:,2),t,zeros(length(denv)-1,1),0,1,1);
z(:,3)=sig(3)*tfsim(numw,denw,0,nse(:,3),t,zeros(length(denw)-1,1),0,1,1);
%
return
