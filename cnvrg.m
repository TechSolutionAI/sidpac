function lstop = cnvrg(f,x,fp,xp,tol)
%
%  CNVRG  Checks convergence criteria.  
%
%  Usage: lstop = cnvrg(f,x,fp,xp,tol);
%
%  Description:
%
%    Checks optimization convergence criteria and 
%    sets logical variable lstop accordingly.
%
%  Input:
%    
%       f = cost value for current minimizing parameter vector.
%       x = current minimizing parameter vector.
%      fp = cost value for past minimizing parameter vector.
%      xp = past minimizing parameter vector.
%     tol = distance in parameter space that defines convergence.
%
%  Output:
%
%   lstop = convergence criteria flag:
%           = 1 when the convergence criteria are satisfied
%           = 0 otherwise
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      26 Apr 1995 - Created and debugged, EAM.  
%      26 Mar 2002 - Updated convergence criteria, EAM.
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
lstop=0;
tol=abs(tol);
if ((norm(x-xp,inf)<tol) && (norm(f,inf)<tol))
  lstop=1;
end
return
