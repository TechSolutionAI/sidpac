function [wn,zeta] = damps(a,lpo)
%
%  DAMPS  Computes and displays modal damping and natural frequencies.
%
%  Usage: [wn,zeta] = damps(a,lpo);
%
%  Description:
%
%    Computes modal damping and natural frequencies for 
%    an input square matrix or transfer fucntion denominator polynomial, 
%    and displays the results.  
%
%  Input:
%    
%      a = square state-space system matrix, or a vector 
%          of coefficients for a transfer function denominator polynomial.
%    lpo = printed output flag:
%          =  1 for printed output (default)
%          =  0 for no printed output 
%
%  Output:
%
%     wn = natural frequency, rad/s.
%   zeta = damping ratio.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      13 Feb 2006 - Created and debugged, EAM.
%      15 Jun 2017 - Added printed output flag lpo, EAM.
%      25 Aug 2017 - Updated output formatting, EAM.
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
[m,n]=size(a);
if m==1 || n==1
  ev=roots(a);
else
  ev=eig(a);
end
nr=length(ev);
wn=zeros(nr,1);
zeta=zeros(nr,1);
if nargin < 2 || isempty(lpo)
  lpo=1;
end
if lpo==1,
  fprintf('\n\n         Eigenvalue            Damping        Frequency (rad/s)\n'),
end
for j=1:nr,
  if isreal(ev(j))
    zeta(j)=-sign(ev(j));
    wn(j)=-ev(j);
    if lpo==1,
      fprintf('\n%+12.3e                   %6.3f        %11.3e ',...
              ev(j),zeta(j),wn(j)),
    end
  else
    wn(j)=sqrt(ev(j)*conj(ev(j)));
    zeta(j)=-real(ev(j))/wn(j);
    if lpo==1,
      fprintf('\n%+12.3e  %+12.3ei    %6.3f        %11.3e ',...
              real(ev(j)),imag(ev(j)),zeta(j),wn(j)),
    end
  end
end
if lpo==1,
  fprintf('\n\n'),
end
return
