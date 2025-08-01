function zsmep = xsmep(z,f,dt)
%
%  XSMEP  Local endpoint smoothing, excluding the endpoint data.  
%
%  Usage: zsmep = xsmep(z,f,dt);
%
%  Description:
%
%    Smoothes the endpoints of a measured time
%    series z using a time convolution implementation
%    of a low-pass filter with cutoff frequency f for points
%    adjacent to the endpoints, then extrapolates the smoothed
%    adjacent points to obtain the endpoint estimates.  This avoids
%    using the endpoints themselves in the smoothing operation, which
%    produces a better result when the endpoints are very noisy.  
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

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      12 Sep 1997 - Created and debugged, EAM.
%      17 Mar 2009 - Modified to use cubic fit of local smoothed data, EAM.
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
end
ho=ho/hnorm;
h=h/hnorm;
%
%  nx is the number of extrapolated adjacent points used
%  to compute the smoothed endpoints.
%
nx=3;
for i=2:2+nx-1,
  li=npts-i+1;
  zsmep(i,:)=ho*z(i,:);
  zsmep(li,:)=ho*z(li,:);
%
%  One sided smoothing used to avoid the endpoints.
%
  for k=1:nmid,
    zsmep(i,:)=zsmep(i,:)+2.*h(k)*z(i+k,:);
    zsmep(li,:)=zsmep(li,:)+2.*h(k)*z(li-k,:);
  end
end
%
%  Linear least squares slope estimation.
%
X=[ones(nx,1),dt*[1:nx]'];
Y=zsmep([2:2+nx-1],:);
SLPI=X\Y;
X=[ones(nx,1),dt*[-nx:-1]'];
Y=zsmep([npts-nx:npts-1],:);
SLPL=X\Y;
%
%  Extrapolation to estimate the endpoints.
%
zsmep(1,:)=SLPI(1,:);
zsmep(npts,:)=SLPL(1,:);
%
%  Restore the smoothed adjacent points to their original values.
%
zsmep([2:2+nx-1],:)=z([2:2+nx-1],:);
zsmep([npts-nx:npts-1],:)=z([npts-nx:npts-1],:);
return
