function [X,f,phi,b,T] = fmfmod(x,t,n,i,w)
%
%  FMFMOD  Generates the ith-order derivative modulation of x using nth-order Fourier modulating functions.
%
%  Usage: [X,f,phi,b,T] = fmfmod(x,t,n,i,w);
%
%  Description:
%
%    Generates the ith-order derivative modulation of x 
%    using nth-order Fourier modulating functions for frequencies w. 
%    The nth-order modulating function is:
%
%      phi = exp(-jay*w*t)*(exp(-jay*wo*t) - 1).^n
%
%    or 
%
%      phi = sum_k[b(k)*exp(-jay*(w+k*wo)*t)];
%
%    where b(k)=(-1)^k)*binom(n,k)}, T=max(t), wo=2*pi/T, 
%    and jay=sqrt(-1).  The output X contains the frequency-domain data 
%    for the ith derivative of x, modulated to remove endpoint effects, 
%    for the frequency vector w. 
%
%  Input:
%    
%        x = vector time series.  
%        t = time vector, s.
%        n = modulating function order (maximum derivative order).
%        i = modulation derivative order.
%        w = frequency vector, rad/s.
%
%  Output:
%
%        X = ith order derivative modulation of x for frequency vector w.
%        f = frequency vector = w/(2*pi), Hz.
%      phi = vector or matrix of Fourier modulating functions.
%        b = vector of Fourier modulating function coefficients.
%        T = time length, s.
%

%
%    Calls:
%      cvec.m
%      fmf.m
%      fint.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      19 Mar 2018 - Created and debugged, EAM.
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
T=max(t);
jay=sqrt(-1);
wo=2*pi/T;
n=max(0,round(n));
i=max(0,min(i,n));
w=cvec(w);
f=w/(2*pi);
nw=length(w);
nx=size(x,2);
X=zeros(nw,nx);
%
%  Generate the nth-order Fourier modulating functions. 
%
[phi,b]=fmf(t,n,w);
%
%  Assemble the ith-order derivative modulation of x 
%  for the frequency vector w in rad/s.
%
for k=1:n+1,
%
%  Modulation for the ith derivative of x.  
%
  X = X + b(k)*((-jay*(w+(k-1)*wo*ones(nw,1))).^i).*(b(k)*fint(x,t,w+(k-1)*wo*ones(nw,1)));
end
return
