function [Y,num,den] = ftf(p,U,w,x0,c)
%
%  FTF  Frequency-domain transfer function model.  
%
%  Usage: [Y,num,den] = ftf(p,U,w,x0,c);
%
%  Description:
%
%    General SISO transfer function model
%    in the frequency domain.
%
%  Input:
%
%    p = parameter vector.
%    U = input vector in the frequency domain.
%    w = frequency vector, rad/s.
%   x0 = initial state vector.
%    c = 2x1 cell array:
%        c{1} = numerator exponents.
%        c{2} = denominator exponents.
%
%  Output
%
%     Y = model output vector in the frequency domain.
%   num = transfer function numerator polynomial coefficients.
%   den = transfer function denominator polynomial coefficients.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      15 Sep 2000 - Created and debugged, EAM.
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
%
%  Get the exponents of the numerator terms.
%
nexp=c{1};
nnp=length(nexp);
%
%  Get the exponents of the denominator terms. 
%
dexp=c{2};
ndp=np-nnp;
%
%  Numerator and denominator parameters.
%
num=p(1:nnp)';
den=[1,p(nnp+1:np)'];
%
%  Compute model output in the frequency domain
%  for this single-input, single-output (SISO) case.
%
U=U(:,1);
nw=length(w);
jw=sqrt(-1)*w;
numer=(jw(:,ones(1,nnp)).^(ones(nw,1)*nexp));
denom=jw(:,ones(1,ndp+1)).^(ones(nw,1)*dexp);
Y=((numer*num').*U)./(denom*den');
return
