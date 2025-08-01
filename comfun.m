function [y,xp] = comfun(x,p,ip)
%
%  COMFUN  Computes the value of a multivariate polynomial function.  
%
%  Usage: [y,xp] = comfun(x,p,ip);
%
%  Description:
%
%    Computes the function y as an ordinary polynomial expansion 
%    with length(ip) terms.  Vector ip specifies the powers of the 
%    explanatory variables contained in columns of x, and vector p 
%    contains the parameter values.  The powers of the
%    explanatory variables contained in each element of vector ip
%    from least significant digit to most significant digit 
%    correspond to the columns of matrix x in order.  
%
%  Input:
%    
%      x = matrix of explanatory variable vectors.
%      p = vector of parameter values for each polynomial term.
%     ip = vector of integers indicating powers of the explanatory 
%          variables for each polynomial term.
%
%  Output:
%
%      y = polynomial function of the explanatory variables in x.
%     xp = matrix of explanatory variable functions generated
%          from x according to ip.  
%

%
%    Calls:
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      14 Nov 1995 - Created and debugged, EAM.
%      10 Dec 2000 - Vectorized and changed input/output, EAM.
%      09 Feb 2015 - Updated notation and documentation, EAM.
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
[npts,nvar]=size(x);
nterms=length(ip);
% p=cvec(p);
%
%  Generate the polynomial function matrix and the final model
%  output based on the polynomial functions.
%
xp=ones(npts,nterms);
for i=1:nterms,
  indx=ip(i);
  for j=1:nvar,
    ji=round(rem(indx,10));
    if ji~=0
      xp(:,i)=xp(:,i).*(x(:,j).^ji);
    end
    indx=floor(indx/10);
  end
end
%
%  Compute the model output.
%
y=xp*p(1:nterms);
return
