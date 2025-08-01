function [phi,b,T] = fmf(t,n,w,lplot)
%
%  FMF  Generates the nth-order Fourier modulating function for time vector t.
%
%  Usage: [phi,b,T] = fmf(t,n,w,lplot);
%
%  Description:
%
%    Generates the nth order Fourier modulating function using:
%
%      phi = exp(-jay*w*t)*(exp(-jay*wo*t) - 1).^n
%
%    or 
%
%      phi = sum_k[b(k)*exp(-jay*(w+k*wo)*t)];
%
%    where b(k)=(-1)^k)*binom(n,k)}, T=max(t), wo=2*pi/T, 
%    and jay=sqrt(-1).  Real and imaginary parts of phi are plotted 
%    when lplot is set to 1.  
%
%  Input:
%    
%        t = time vector, s.
%        n = Fourier modulating function order.
%        w = frequency vector, rad/s.
%    lplot = plot flag for real and imaginary parts of phi (optional):
%            = 0 for no plots (default).
%            = 1 for plots.
%
%  Output:
%
%      phi = vector or matrix of Fourier modulating functions.
%        b = vector of Fourier modulating function coefficients.
%        T = time length, s.
%

%
%    Calls:
%      cvec.m
%      binom.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      20 Mar 2018 - Created and debugged, EAM.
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
npts=length(t);
T=max(t);
if nargin < 4 || isempty(lplot)
  lplot=0;
end
jay=sqrt(-1);
wo=2*pi/T;
n=max(0,round(n));
w=cvec(w);
nw=length(w);
phi=zeros(npts,nw);
%
%  Compute the b coefficients.
%
b=zeros(n+1,1);
for k=0:n,
  b(k+1)=((-1)^k)*binom(n,k);
end
%
%  Compute the Fourier modulating functions
%  for each frequency in w. 
%
for i=1:nw,
%   phi(:,i)=exp(-jay*w(i)*t).*(exp(-jay*wo*t)-ones(npts,1)).^n;
  for k=1:n+1,
    phi(:,i)=phi(:,i) + b(k)*exp(-jay*(w(i)+(k-1)*wo)*t);
  end
%
%  Plot the real and imaginary parts of phi.
%
  if lplot==1
    subplot(2,1,1),plot(t,real(phi(:,i))),grid on,ylabel('Real'),
    title(['Fourier modulating function, order ',num2str(n)]),
    subplot(2,1,2),plot(t,imag(phi(:,i))),grid on,ylabel('Imag'),xlabel('time (s)'),
    fprintf('\n Fourier modulating function, order n = %i ',n),
    fprintf('\n Frequency = %4.2f Hz',w(i)/(2*pi)),
    if i<nw
      fprintf('\n\n Press any key to continue ... '),pause,fprintf('\n\n'),
    else
      fprintf('\n\n'),
    end
  end
end
return
