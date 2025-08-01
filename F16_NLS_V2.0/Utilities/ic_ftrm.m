function [x0,u0] = ic_ftrm(p,xfree,xinit,ufree,uinit,ac)
%
%  IC_FTRM  Sets initial conditions based on trim results.  
%
%  Usage: [x0,u0] = ic_ftrm(p,xfree,xinit,ufree,uinit,ac);
%
%  Description:
%
%    This function assembles the initial state vector x0
%    and initial control vector u0, using results from the trim solution.  
%
%  Input:
%    
%       p = trim parameter vector.
%   xfree = vector indicating free states for trim:
%           = 1 for free state
%           = 0 for fixed state
%   xinit = initial state vector for trim, 
%           including fixed state values.
%   ufree = vector indicating free controls for trim:
%           = 1 for free control
%           = 0 for fixed control
%   uinit = initial control vector for trim, 
%           including fixed control values.
%      ac = name of the aircraft, e.g., 'f16' or 'f4'.
%
%  Output:
%
%      x0 = initial state vector.
%      u0 = initial control vector.
%

%
%    Calls:
%      ac_tgear.m, e.g. f16_tgear.m or f4_tgear.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      12 Apr 2002 - Created and debugged, EAM.
%      02 Dec 2006 - Modified to a generic form that works 
%                    for many different aircraft, EAM.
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

%
%  Assign elements of the x and u vectors for trimming.
%
x0=xinit;
ns=length(x0);
u0=uinit;
nc=length(u0);
np=0;
for i=1:ns,
  if xfree(i)==1
    np=np+1;
    x0(i)=p(np);
  end
end
for i=1:nc,
  if ufree(i)==1
    np=np+1;
    u0(i)=p(np);
  end
end
%
%  Check input parameter vector length against
%  the trim option selections.  
%
if length(p)~=np
  error('Parameter length mismatch in ic_ftrm.m')
end
%
%  Set engine power state equal to the power command  (bypass engine lag).
%
x0(13)=eval([ac,'_tgear(u0(1));']);
return
