function val = int1(x1,x1vec,dvec)
%
%  INT1  One-dimensional linear interpolation.  
%
%  Usage: val = int1(x1,x1vec,dvec);
%
%  Description:
%
%    Finds a linearly interpolated value from input 
%    data vector dvec, which is tabulated for the values 
%    in x1vec by row.  Input x1 is the independent variable 
%    value corresponding to x1vec.  Elements of input 
%    vector x1vec must increase monotonically.  If dvec 
%    is a matrix of column vectors, output val
%    is a row vector of interpolated values for each
%    column of dvec.  If x1 is a vector of values, then
%    val is a vector or matrix of interpolated values.  
%
%  Input:
%    
%      x1 = independent variable value.  
%   x1vec = vector of tabulated values for x1.  
%    dvec = data vector or matrix.  
%
%  Output:
%
%     val = linear interpolation value for x1.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      19 Jul 2000 - Created and debugged, EAM.
%      09 Apr 2014 - Modified to work for vector input x1, EAM.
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
npts=length(x1);
val=zeros(npts,size(dvec,2));
n1=length(x1vec);
%
%  Loop on number of interpolations.
%
for n=1:npts,
%
%  Find lower bound index for x1.
%
  i=find(x1(n)>=x1vec, 1, 'last' );
%
%  Set lower bound to 1 when x1 is lower
%  than all elements of x1vec.
%
  if isempty(i)
    i=1;
  end
%
%  Set upper bound to n1-1, so data can 
%  be extrapolated at the high end.  
%
  i=min(n1-1,i);
%
%  Fractional index position of x1.
%
  dx1=((x1(n)-x1vec(i))/(x1vec(i+1)-x1vec(i)));
%
%  Independent variable x1 linear interpolation.
%  The dvec data is extrapolated if x1 is outside 
%  the limits of x1vec.
%
  val(n,:)=dvec(i,:)+dx1*(dvec(i+1,:)-dvec(i,:));
end
return
