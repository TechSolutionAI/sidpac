function [X,f] = dft(x,t,f)
%
%  DFT  Computes the discrete Fourier transform using the definition (i.e., no FFT).
%
%  Usage: [X,f] = dft(x,t,f);
%
% 
%  Description:   
% 
%    Computes the discrete Fourier transform
%    for an input vector or matrix x, with the  
%    maximum number of frequency points = size(x,1).  
%    The discrete Fourier transform is computed 
%    by the definition, with no FFT algorithm. 
%    Input frequency vector is used if provided, 
%    otherwise the standard frequency vector for the 
%    discrete Fourier transform is used.  
%
%  Input:
%
%    x = vector or matrix of time series data.  
%    t = time vector, s.
%    f = frequency vector, Hz. (optional)
%
%  Output:
%
%    X = discrete Fourier transform.
%    f = frequency vector, Hz.
%
%

%
%    Calls:
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      05 Nov  2001 - Created and debugged, EAM.
%      13 Nov  2007 - Changed dt calculation, EAM.
%      05 Oct  2009 - Added arbitrary frequency vector capability, EAM.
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
[N,n]=size(x);
t=cvec(t);
dt=t(2)-t(1);
%
%  Discrete frequency vector.
%
if nargin < 3 || isempty(f)
  f=[0:1:N-1]'/N;
%
%  Dimensionalize the frequency vector.
%
  f=f/dt;
else
  f=cvec(f);
end
f=max(0,min(f,1/dt));
jay=sqrt(-1);
%
%  The discrete Fourier transform basis functions 
%  are in the rows of Wki. 
%
Wki=exp((-jay*2*pi*f)*t');
%
%  Compute the discrete Fourier transform the hard way.
%
X=Wki*x;
return
