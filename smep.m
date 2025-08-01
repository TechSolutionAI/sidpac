function zsmep = smep(z,f,dt)
%
%  SMEP  Computes smoothed endpoints for a measured time series.  
%
%  Usage: zsmep = smep(z,f,dt);
%
%  Description:
%
%    Smoothes the endpoints of a measured time
%    series z using a time convolution implementation
%    of a low pass filter with cutoff frequency f.  
%
%  Input:
%    
%     z = vector or matrix of measured time series.
%     f = low pass filter cutoff frequency, Hz.
%    dt = sampling interval, s.
%
%  Output:
%
%    zsmep = vector or matrix of measured time series
%            with smoothed endpoints.  

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      14 May 1997 - Created and debugged, EAM.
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
[npts,no]=size(z);
zsmep=z;
nmid=round(npts/2.-0.1);
ffac=pi;
ft=f + ffac/(nmid*dt);
w=2.*pi*f;
wt=2.*pi*ft;
dw=wt-w;
h=0*ones(nmid,1);
ho=f+ft;
hnorm=ho;
for i=1:nmid,
  h(i)=(pi/(2.*i*dt))*((sin(wt*i*dt)+sin(w*i*dt))/...
         (pi^2-(dw*i*dt)^2));
  hnorm=hnorm + 2.*h(i);
end;
ho=ho/hnorm;
h=h/hnorm;
zsmep(1,:)=ho*z(1,:);
zsmep(npts,:)=ho*z(npts,:);
for k=1:nmid,
  zsmep(1,:)=zsmep(1,:)+2.*h(k)*z(1+k,:);
  zsmep(npts,:)=zsmep(npts,:)+2.*h(k)*z(npts-k,:);
end
return
