function yd = comfund(x,p,ip,n)
%
%  COMFUND  Computes the partial derivative of a multivariate polynomial function.  
%
%  Usage: yd = comfund(x,p,ip,n);
%
%  Description:
%
%    Computes the partial derivative of the function y 
%    with respect to the nth explanatory variable in x, where y is 
%    an ordinary polynomial expansion with length(ip) terms.  
%    Vector ip specifies the powers of the explanatory
%    variables contained in columns of x, and vector p 
%    contains the parameter values.  The powers of the
%    explanatory variables contained in each element of vector ip
%    from least significant digit to most significant digit 
%    correspond to the columns of matrix x in order.  
%    The integer n indicates the explanatory variable for 
%    the partial derivative, e.g., n=1 for the partial derivative
%    with respect to the explanatory variable in column 1 of input x.  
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
%     yd = partial derivative of the polynomial function 
%          with respect to the nth explanatory variable in x.
%

%
%    Calls:
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      09 Feb 2015 - Created and debugged, EAM.
%      18 Sep 2015 - Corrected error when x has zero values, EAM.
%      18 Feb 2016 - Updated documentation, EAM.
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
n=max(1,min(round(n),size(x,2)));
%
%  Generate the polynomial function matrix and the final model
%  output based on the polynomial functions.
%
xp=ones(npts,nterms);
for i=1:nterms,
  indx=ip(i);
  for j=1:nvar,
    ji=round(rem(indx,10));
%
%  Power rule of differentiation if j==n, 
%  otherwise normal term assembly.  
%  If ji==0 and j==n, the term is zero.  
%
    if j==n
      if ji==0
        xp(:,i)=zeros(npts,1);
      else
        xp(:,i)=ji*xp(:,i).*(x(:,j).^(ji-1));
      end
    else
      xp(:,i)=xp(:,i).*(x(:,j).^ji);
    end
    indx=floor(indx/10);
  end
end
%
%  Compute the model partial derivative output.
%
yd=xp*p(1:nterms);
return
