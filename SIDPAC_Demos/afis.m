function [X,f] = afis(A,wo,t,w,lsc)
%
%  AFIS  Analytic finite Fourier integral of a sinusoid for arbitrary time and frequencies.
%
%  Usage: [X,f] = afis(A,wo,t,w,lsc);
%
%  Description:
%
%    Analytically evaluates the finite Fourier integral for 
%    x = A*sin(wo*t) when lsc=0, or x = A*cos(wo*t) when lsc = 1,
%    over the time defined by vector t, for each element of w, 
%    where w is a vector of frequencies in rad/s.  
%
%  Input:
%    
%      A = sinusoid amplitude.
%     wo = sinusoid frequency, rad/s.
%      t = time vector.
%      w = frequency vector for the Fourier transform, rad/s.
%    lsc = sinusoid flag:
%          = 0 for x = A*sin(wo*t) (default).
%          = 1 for x = A*cos(wo*t).
%
%  Output:
%
%      X = complex value of the Fourier integral for A*sin(wo*t).
%      f = frequency vector, Hz.
%

%
%    Calls:
%      cvec.m
%      sincs.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      03 Nov 2017 - Created and debugged, EAM. 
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
%
%  Default to sine function.
%
if nargin < 5 || isempty(lsc)
  lsc=0;
end
%
%  Analytically compute the finite Fourier integral 
%  for each frequency in the input frequency vector w.
%
w=cvec(w);
nw=length(w);
X=zeros(npts,nw);
jay=sqrt(-1);
for k=1:nw,
  wp=w(k)+wo;
  wm=w(k)-wo;
  if lsc==1
%
%  A*cos(wo*t)
%
    X(:,k)=0.5*A*t.*(exp(-jay*wp*t/2).*sincs(wp*t/2) ...
                     + exp(-jay*wm*t/2).*sincs(wm*t/2));
%
%  Normalized by time length t.
%
%     X(:,k)=0.5*A.*(exp(-jay*wp*t/2).*sincs(wp*t/2) ...
%                    + exp(-jay*wm*t/2).*sincs(wm*t/2));
  else
%
%  A*sin(wo*t)
%
    X(:,k)=0.5*jay*A*t.*(exp(-jay*wp*t/2).*sincs(wp*t/2) ...
                         - exp(-jay*wm*t/2).*sincs(wm*t/2));
%
%  Normalized by time length t.
%
%     X(:,k)=0.5*jay*A.*(exp(-jay*wp*t/2).*sincs(wp*t/2) ...
%                        - exp(-jay*wm*t/2).*sincs(wm*t/2));
  end
end
%
%  Compute the associated frequencies in Hz.
%
f=w/(2*pi);
return
