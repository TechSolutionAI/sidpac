function [Xd,f,X,Xdo] = fintd(x,t,w)
%
%  FINTD  High-accuracy finite Fourier integral of a time derivative for arbitrary frequencies.
%
%  Usage: [Xd,f,X,Xdo] = fintd(x,t,w);
%
%  Description:
%
%    Evaluates the finite Fourier integral whose integrand is 
%
%                  (dx/dt).*exp(-jay*w(k)*t)
%
%    over the time defined by vector t, for each (kth) 
%    element of w, where w is a vector of frequencies in rad/s.  
%    Multiplicative and endpoint corrections are made  
%    using third order Filon coefficients, and non-zero endpoint 
%    corrections for the transform of the time derivative are made
%    so that the integral is evaluated with high accuracy. 
%    Arbitrary frequency resolution is achieved using a 
%    modified discrete Fourier transform called the chirp z-transform.
%
%  Input:
%    
%     x = matrix of column vector time series for the Fourier integral (not the time derivatives).
%     t = time vector.
%     w = frequency vector for the chirp z-transform, rad/s.
%
%  Output:
%
%    Xd = complex value of the Fourier integral for the time derivative of x.  
%     f = frequency vector for the chirp-z transform, Hz.
%     X = complex value of the Fourier integral for x.
%   Xdo = complex value of Xd before non-zero endpoint corrections.  
%

%
%    Calls:
%      cvec.m
%      fint.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%     15 May 2009 - Created and debugged, EAM.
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
t=cvec(t);
%
%  Compute the high-accuracy finite Fourier integral.
%
[npts,n]=size(x);
X=fint(x,t,w);
%
%  Compute the finite Fourier integral for the 
%  time derivative of x, correcting for non-zero endpoints.
%
w=cvec(w);
jw=sqrt(-1)*w;
Xdo=repmat(jw,1,n).*X;
%
%  Non-zero endpoint correction.
%
T1=t(npts);
T0=t(1);
Xdc=exp(-jw*T1)*x(npts,:)-exp(-jw*T0)*x(1,:);
Xd=Xdo + Xdc;
%
%  Compute the associated frequencies.
%
f=w/(2*pi);
return
