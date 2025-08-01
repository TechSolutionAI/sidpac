function [A,B,C,D] = scf(num,den)
%
%  SCF  Converts a transfer function model to state-space model canonical form.  
%
%  Usage: [A,B,C,D] = scf(num,den);
%
%  Description:
%
%    Computes an equivalent state-space form for 
%    the input numerator and denominator of a single 
%    transfer function.  The state space matrices are 
%    in canonical form, so that the transfer function 
%    coefficients appear directly in the state space matrices, 
%    and the states of the state-space model are the output 
%    and its derivatives.  
%
%  Input:
%
%     num = transfer function numerator vector.
%     den = transfer function denominator vector.
%
%  Output:
%
%    A,B,C,D = system matrices in canonical form.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      29 Oct 2007 - Created and debugged, EAM.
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
num=num(1,:);
m=length(num)-1;
n=length(den)-1;
if n < m
  error('Not a proper rational transfer function');
end
%
%  Make sure the leading denominator coefficient is one.
%
if den(1)~=1.0
  anorm=den(1);
  den=den/anorm;
  num=num/anorm;
end
%
%  Control matrix, all zeros except 1 for the last row.  
%
B=zeros(n,1);
B(n)=1;
%
%  System matrix has ones on the super-diagonal,
%  and negative denominator coefficients in the last row. 
%
A=eye(n,n);
if n > 1
  A([1:n-1],:)=A([2:n],:);
end
A(n,:)=-den(n+1:-1:2);
%
%  Output matrix C is a single row.
%  Direct feedthrough matrix D is zero, 
%  unless the numerator and denominator
%  order are the same.  
%
C=zeros(1,n);
if m == n
  C(1:m)=num(m+1:-1:2) - num(1)*den(n+1:-1:2);
  D=num(1);
else
  C(1:m+1)=num(m+1:-1:1);
  D=0;
end
return
