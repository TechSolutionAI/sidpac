function c = binom(n,k)
%
%  BINOM  Computes the n choose k binomial coefficient.
%
%  Usage: c = binom(n,k);
%
%  Description:
%
%    Computes the n choose k binomial coefficient.
%    The output c is set to zero when k > n or when n or k is negative.  
%
%  Input:
%    
%    n = positive integer for total number of items.
%    k = positive integer for number of items to be chosen.
%
%  Output:
%
%    c = number of ways k items can be chosen from n items.
%

%
%    Calls:
%      fac.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      14 Jan 2010 - Created and debugged, EAM.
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
if k > n || k < 0 || n < 0
  c = 0;
  return
else
  c = fac(n)/(fac(k)*fac(n-k));
end
return
