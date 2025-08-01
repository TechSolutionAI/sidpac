function [indx,n,iord] = rigen(nord,maxord,lopt)
%
%  RIGEN  Generates all possible multivariate polynomial regressor indices, within specified order limits.  
%
%  Usage: [indx,n,iord] = rigen(nord,maxord,lopt);
%
%  Description:
%
%    Generates all possible regressor indices, with maximum 
%    variable orders in nord, and maximum order for each model term 
%    in maxord.  Each index is an integer, with the value in each 
%    decimal place indicating the exponent of the corresponding 
%    variable.  For example:
%
%    function index 204 means (x1^4)*(x2^0)*(x3^2)
%
%    where x=[x1,x2,x3].  Output iord contains the total order for 
%    each term.  The value of iord for the example term is 4 + 0 + 2 = 6.  
%
%  Input:
%    
%      nord = vector of maximum variable orders.
%    maxord = maximum order of each model term.
%      lopt = flag for including or excluding constant 
%             and linear terms (optional):
%               = 0 to exclude constant and linear terms (default)
%               = 1 to include constant and linear terms
%
%  Output:
%
%     indx = vector of all possible legal function indices.
%        n = number of legal function indices.
%     iord = vector containing the order of each legal function index. 
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      03 Jan 2010 - Created and debugged, EAM.
%      16 Feb 2015 - Streamlined operation for a large number of variables,
%                    removed use of mordchk.m, EAM.  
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
nvar=length(nord);
if nargin < 3 || isempty(lopt)
  lopt=0;
end
maxord=min(maxord,sum(nord));
%
%  Generate the vector of legal indices.
%
%  Start with the constant term 
%  and all first variable possibilities.
%
indx=[0:nord(1)]';
indx=indx(find(indx<=maxord));
%
%  Sum of all exponents is stored in iord.  
%
iord=indx;
%
%  Now add indices associated with additional variables.
%  This process enforces the nord and maxord limits. 
%
for j=2:nvar,
  cindx=indx;
  ciord=iord;
  for k=1:nord(j),
    for ki=1:length(cindx),
      if ciord(ki)+k <= maxord
        indx=[indx;cindx(ki)+k*10^(j-1)];
        iord=[iord;ciord(ki)+k];
      end
    end
  end
end
%
%  Exclude constant and linear terms if lopt=0. 
%
if lopt==0
  nlindx=find(iord > 1);
  if ~isempty(nlindx)
    indx=indx(nlindx);
    iord=iord(nlindx);
  else
    indx=[];
    iord=[];
  end
end
%
%  Sort according to ascending term order.
%
if ~isempty(indx)
  [iord,sindx]=sort(iord);
  indx=indx(sindx);
  n=length(indx);
else
  n=[];
end
return
