function [b,f,gv] = fftsinser(z,dt,ldir)
%
%  FFTSINSER  Computes Fourier sine series coefficients using the FFT.  
%
%  Usage: [b,f,gv] = fftsinser(z,dt,ldir);
%
%  Description:
%
%    Computes Fourier sine series coefficients for vector or matrix
%    of measured time series using the Fast Fourier Transform (FFT).  
%    The time series are detrended(endpoints fixed to zero) 
%    and reflected about the origin first to produce an odd function of time.  
%    This means the Fourier series will have only sine terms and the 
%    magnitudes of the Fourier coefficients for the deterministic parts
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
%      24 May 2013 - Created and debugged, EAM.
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
%  Frequency vector for the fft. 
%
f=[0:1:npts-1]'/(2*npts*dt);
%
%  Previous slower method implemented in fsinser.m:
%
% b=zeros(npts,n);
% f=[0:1:npts-1]'/(2*npts*dt);
% for k=0:1:npts-1,
%   b(k+1,:)=(gv'*sin(k*pi*[0:1:npts-1]'/npts))';
% end
% if ldir==1
%   b=b*(2/npts);
% end
%
%  This program is much faster than fsinser.m, 
%  and produces equivalent numerical results.  
%
%  Compute the sine series coefficients for the 
%  reflected time series, using the fft, for speed.
%  Reflect forward in time, adding an additional zero 
%  in between, so that the fft output can be converted 
%  to Fourier sine series coefficients.  
%
%  Ref: Press et al., Numerical Recipes in Fortran, 2nd edition, 
%       Cambridge University Press, 1992, p. 508.  
%
  gvr=[gv;zeros(1,n);-flipud(gv([2:npts],:))];
%
%  Reflected time series has 2*npts data points, 
%  and results in a pure sine series with no
%  discontinuities in magnitude or slope at the endpoints.
%  The number of unique frequencies from the fft is 2*npts, 
%  because the reflected time series has 2*npts points.  
%
  b=fft(gvr);
%
%  Scale the Fourier sine series coefficients to be consistent
%  with the definition used in both the global Fourier smoothing
%  paper and the textbook.  Skip this step for time series reconstruction.  
%
  if ldir==1
    b=b*(2/npts);
  end
%
%  Retain the frequency-domain data for the defined frequency vector, 
%  and convert fft output to sine series coefficients.  
%  The factor of 2*sqrt(-1) is to convert to sine series coefficients
%  from the fft output, and the minus sign is because of the 
%  negative exponent in the definition of the Fourier transform 
%  implemented in the MATLAB fft function.  
%
b=b([1:npts],:)/(-2*sqrt(-1));
%
%  Remove small imaginary parts from round-off error.
%
b=real(b);
return
