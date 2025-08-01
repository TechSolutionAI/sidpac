function [b,f,gv] = fsinser(z,dt,ldir)
%
%  FSINSER  Computes Fourier sine series coefficients.  
%
%  Usage: [b,f,gv] = fsinser(z,dt,ldir);
%
%  Description:
%
%    Computes Fourier sine series coefficients for vector or matrix
%    of measured time series.  The time series are detrended
%    (endpoints fixed to zero) and reflected about the origin
%    first to produce an odd function of time.  This means the 
%    Fourier series will be only sine terms and the magnitudes of 
%    the Fourier coefficients for the deterministic part
%    of the measured time series decrease with the cube of the 
%    number of terms retained in the Fourier sine series.  
%    Because the Fourier sine series is its own inverse, 
%    this code can also be used for reconstructing time series 
%    from Fourier sine coefficients, according to input ldir.  
%
%  Input:
%    
%       z = vector or matrix of measured time series.
%      dt = sampling interval, s.
%    ldir = transform direction flag:
%           =  1 to compute Fourier coefficients from time series (default)
%           = -1 to reconstruct the time series from Fourier coefficients 
%
%  Output:
%
%      b  = vector or matrix of Fourier sine series coefficients
%           for detrended time series reflected about the origin.  
%      f  = vector of frequencies for the Fourier sine series coefficients.
%      gv = vector or matrix of input time series with endpoint 
%           discontinuities removed.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      06 Apr 1997 - Created and debugged, EAM.
%      24 May 2013 - Updated the code, added ldir option, EAM.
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
[npts,n]=size(z);
%
%  Provide default ldir, if necessary.
%
if nargin < 3 || isempty(ldir) || (ldir~=1 && ldir~=-1)
  ldir=1;
end
%
%  Detrend to remove endpoint discontinuities 
%  by pinning the endpoints to zero.
%  Only do this when going from time domain 
%  to frequency domain, not the reverse.  
%
if ldir==1
  iv=[0:1:npts-1]'/(npts-1);
  gv=z-ones(npts,1)*z(1,:) - iv*(z(npts,:)-z(1,:));
else
  gv=z;
end
%
%  Fourier sine series calculation.
%
b=zeros(npts,n);
%
%  Natural harmonic frequency vector.
%
f=[0:1:npts-1]'/(2*(npts-1)*dt);
%
%  FFT frequency vector.
%
% f=[0:1:npts-1]'/(2*npts*dt);
%
%  Fourier sine transform.
%
for k=0:1:npts-1,
%
%  Natural harmonic frequency vector.
%
  b(k+1,:)=(gv'*sin(k*pi*[0:1:npts-1]'/(npts-1)))';
%
%  FFT frequency vector.
%
%   b(k+1,:)=(gv'*sin(k*pi*[0:1:npts-1]'/npts))';
end
if ldir==1
  b=b*(2/(npts-1));
end
return
