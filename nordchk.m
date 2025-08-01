function lchk = nordchk(indx,nord)
%
%  NORDCHK  Makes multiple explanatory variable order checks. 
%
%  Usage: lchk = nordchk(indx,nord);
%
%  Description:
%
%    Checks that maximum allowable orders for all explanatory
%    variables represented by the input function index  
%    are not exceeded.  Note that the elements of nord 
%    counting upward apply to the tens places of the integer indx 
%    moving right to left, so element 1 of nord
%    applies to the ones place of indx, element 2 of nord 
%    applies to the tens place of indx, and so on.  
%
%  Input:
%    
%     indx = function index.
%     nord = vector of maximum allowable variable orders.
%
%  Output:
%
%     lchk = logical output for the order check.
%            = 0 when no maximum order is not exceeded.
%            = 1 when at least one maximum order is exceeded.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      03 Jan 2010 - Created and debugged, EAM.
%      27 Feb 2012 - Updated and corrected, EAM.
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
lchk=0;
nvar=length(nord);
ivec=zeros(1,nvar);
%
%  Assemble a vector of integers representing
%  the numbers in indx.  
%
for i=1:nvar,
  ivec(i)=rem(fix(indx/(10^(i-1))),10);
end
%
%  Check the indices against the limit.
%
if any(ivec>nord)
  lchk=1;
end
return
