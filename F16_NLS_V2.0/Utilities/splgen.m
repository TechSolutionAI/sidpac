function x = splgen(data,kts,n,ldir,lem)
%
%  SPLGEN  Generates spline functions.  
%
%  Usage: x = splgen(data,kts,n,ldir,lem);
%
%  Description:
%
%    Computes nth order splines of the input data vector, 
%    using the values in input vector kts for the knots.  
%    Input ldir indicates one-sided (ldir=1) splines 
%    or two-sided (ldir=2) splines.  The knot values should be
%    specified as positive for either one-sided or two-sided splines.  
%    For two-sided splines, both positive and negative values of the 
%    knots will be implemented.  Input lem determines if 
%    error messages will appear when spline knots are out of range. 
%    Inputs ldir and lem are optional.    
%
%  Input:
%    
%    data = input data vector.
%     kts = vector of values for the knots.
%       n = spline order.
%    ldir = one-sided or two-sided flag (optional):
%           = 1 for one-sided (default)
%           = 2 for two-sided
%     lem = error message flag (optional):
%           = 0 for no error messages (default)
%           = 1 for error messages
%
%  Output:
%
%    x = matrix of spline functions in order of the input knot sequence.
%

%
%    Calls:
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      10 Mar 1996 - Created and debugged, EAM.
%      29 Jan 2004 - Updated and changed name from spl.m to splgen.m, EAM.
%      29 Dec 2011 - Upgraded knot location error checking, EAM.
%      10 Feb 2015 - Implemented option for one-sided or two-sided splines, EAM.
%      16 Feb 2015 - Added option to turn off error messages, EAM.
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
n=round(n);
kts=cvec(kts);
nk=length(kts);
data=cvec(data);
npts=length(data);
x=zeros(npts,nk);
%
%  Check lem input.
%
if nargin < 5 || isempty(lem)
  lem=0;
end
lem=max(0,min(round(lem),1));
%
%  Check ldir input.
%
if nargin < 4 || isempty(ldir)
  ldir=1;
end
ldir=max(1,min(round(ldir),2));
%
%  Knot locations must be positive.
%
kts=abs(kts);
%
%  Make sure knot locations are legal.
%
lchk=0;
hchk=0;
for j=1:nk,
  if kts(j) < min(abs(data))
    lchk = lchk + 1;
  end
  if kts(j) > max(abs(data))
    hchk = hchk + 1;
  end
end
if lchk==nk && lem==1
  fprintf('\n All knots out of range (too low) \n\n')
end
if hchk==nk && lem==1
  fprintf('\n All knots out of range (too high) \n\n')
  fprintf(' Spline functions are all zero \n\n')
end
%
%  Generate the splines.
%
for j=1:nk,
  indx=find(data>=kts(j));
  if ~isempty(indx)
    x(indx,j)=(data(indx)-kts(j)*ones(length(indx),1)).^n;
  end
  if ldir==2
    indx=find(-data>=kts(j));
    if ~isempty(indx)
      x(indx,j)=x(indx,j) - (-data(indx)-kts(j)*ones(length(indx),1)).^n;
    end
  end
end
return
