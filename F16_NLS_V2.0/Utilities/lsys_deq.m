function xd = lsys_deq(u,x,c)
%
%  LSYS_DEQ  Computes state derivatives for linear equations of motion.  
%
%  Usage: xd = lsys_deq(u,x,c);
%
%  Description:
%
%    Computes the state derivatives for  
%    linear dynamic equations of motion.
%
%  Input:
%    
%    u = input vector. 
%    x = state vector. 
%    c = c.A = system matrix.
%        c.B = control matrix.
%
%  Output:
%
%    xd = state vector time derivative.
%

%
%    Calls:
%      None
%      
%    Author:  Eugene A. Morelli
%
%    History:  
%      02 Jan 2010 - Created and debugged, EAM.
%      14 Jan 2010 - Changed name to lsys_deq.m for consistency, EAM.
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
xd=c.A*x + c.B*u;
return
