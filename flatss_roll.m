function [Y,A,B,C,D] = flatss_roll(p,U,w,x0,c)
%
%  FLATSS_ROLL  Frequency-domain lateral state-space roll mode model.  
%
%  Usage: [Y,A,B,C,D] = flatss_roll(p,U,w,x0,c);
%
%  Description:
%
%    Lateral state-space roll mode model in the frequency domain.
%
%  Input:
%
%    p = parameter vector.
%    U = input vector in the frequency domain.
%    w = frequency vector, rad/s.
%   x0 = initial state vector.
%    c = vector of constants.
%
%  Output:
%
%        Y = model output vector in the frequency domain.
%  A,B,C,D = system matrices.
%
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      10 Aug 2005 - Created and debugged, EAM.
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
np=length(p);
[nw,ni]=size(U);
nw=length(w);
jay=sqrt(-1);
jw=jay*w;
%
%  System matrices.
%
A=[p(1)];
B=[p(2)];
[ns,ni]=size(B);
C=eye(ns,ns);
[no,ns]=size(C);
D=zeros(no,ni);
%
%  Multiple input - lateral stick, rudder pedal.
%
Ul=U;
%
%  Estimate input time delay in the frequency domain. 
%
%Ul=zeros(nw,ni);
%for k=1:ni,
%  Ul(:,k)=U(:,k).*exp(-jw*p(np-ni+k));
%end
%
%  Determine whether to use equation error or output error formulation.
%
if ~isreal(c)
%
%  Equation error.
%
  Y=zeros(nw,no);
  Z=c;
  for i=1:nw,
    Y(i,:)=(A*Z(i,:).' + B*Ul(i,:).').';
  end
else
%
%  Output error.
%
  Y=zeros(nw,no);
  for i=1:nw,
    x=(jw(i)*eye(ns,ns)-A)\(B*Ul(i,:).');
    Y(i,:)=(C*x + D*Ul(i,:).').';
  end
end
return
