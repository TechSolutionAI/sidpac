function [val,valo,corfac,endcor,f,X] = fint(x,t,w)
%
%  FINT  High-accuracy finite Fourier integral for arbitrary frequencies.
%
%  Usage: [val,valo,corfac,endcor,f,X] = fint(x,t,w);
%
%  Description:
%
%    Evaluates the finite Fourier integral whose integrand is 
%
%                  x(t).*exp(-jay*w(k)*t)
%
%    over the time defined by vector t, for each (kth) 
%    element of w, where w is a vector of frequencies in rad/s.  
%    Multiplicative and endpoint corrections are made  
%    using third order Filon coefficients, so that
%    the integral is evaluated with high accuracy. 
%    Arbitrary frequency resolution is achieved using a 
%    modified discrete Fourier transform called the chirp z-transform.
%
%  Input:
%    
%     x = matrix of column vector time series in the Fourier integral.
%     t = time vector.
%     w = frequency vector for the chirp z-transform, rad/s.
%
%  Output:
%
%      val = complex value of the Fourier integral.  
%     valo = complex value of the Fourier integral without corrections.
%   corfac = multiplicative correction factor for the discrete Fourier transform.
%   endcor = additive correction for the endpoints. 
%        f = frequency vector for the chirp-z transform, Hz.
%        X = complex chirp-z transform vector corresponding to x.
%

%
%    Calls:
%      czts.m
%      ficor.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%     08 May 1996 - Created and debugged, EAM.
%     02 Mar 2000 - Allow row or column vector w input, EAM.
%     18 Dec 2015 - Changed notation to match the textbook, EAM.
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
%  Define constants.
%
[npts,n]=size(x);
dt=t(2)-t(1);
jay=sqrt(-1);
M=length(w);
val=zeros(M,n);
valo=val;
%
%  Apply the zoom Fourier transform.
%
f0=w(1)/(2*pi);
f1=w(M)/(2*pi);
df=(f1-f0)/(M-1);
A=exp(jay*2*pi*f0*dt);
if M > 1
  phi=2*pi*df*dt;
else
  phi=0;
end
%
%  Fourier transform definition: X(f)=integral[x(t).*exp(-jay*w*t)dt] on [a,b].
%  Program czts switches the sign of the exponent of Z (i.e., jay*phi).
%
Z=exp(-jay*phi);
X=czts(x,M,Z,A);
%
%  Compute the associated frequencies.
%
if M > 1
  f=[f0:df:f1]';
else
  f=f0;
end
w=2*pi*f;
%
%  Compute multiplicative and endpoint corrections.
%
for j=1:n,
  [corfac,endcor]=ficor(x(:,j),t,w);
%
%  Do the final calculations, including corrections.
%
  val(:,j)=dt*exp(-jay*w*t(1)).*(corfac.*X(:,j) + endcor);
  valo(:,j)=dt*exp(-jay*w*t(1)).*X(:,j);
end
return
