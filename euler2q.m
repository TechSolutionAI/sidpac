function q = euler2q(phi,the,psi)
%
%  EULER2Q  Converts quaternion q to Euler angles.  
%
%  Usage: q = euler2q(phi,the,psi);
%
%  Description:
%
%    Computes the Euler-Rodrigues quaternion for the input 
%    Euler angles using the yaw-pitch-roll sequence.  
%    If phi, the, and psi are vectors, then 
%    q is a matrix of row vector quaternions.  
%
%  Input:
%    
%    phi = Euler roll angle, rad.
%    the = Euler pitch angle, rad.
%    psi = Euler yaw angle, rad.
%
%  Output:
%
%    q = quaternion = [q0, qx, qy, qz].
%

%
%    Calls:
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      31 Aug 2008 - Created and debugged, EAM.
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
phi=cvec(phi);
the=cvec(the);
psi=cvec(psi);
if length(phi)~=length(the) || length(the)~=length(psi) || length(phi)~=length(psi)
  error('Improper input vector lengths'),
end
cphi2=cos(phi/2);
sphi2=sin(phi/2);
cthe2=cos(the/2);
sthe2=sin(the/2);
cpsi2=cos(psi/2);
spsi2=sin(psi/2);
%
%  Convert Euler angles to quaternion.
%
q0=cphi2.*cthe2.*cpsi2 + sphi2.*sthe2.*spsi2;
qx=sphi2.*cthe2.*cpsi2 - cphi2.*sthe2.*spsi2;
qy=cphi2.*sthe2.*cpsi2 + sphi2.*cthe2.*spsi2;
qz=cphi2.*cthe2.*spsi2 - sphi2.*sthe2.*cpsi2;
%
%
%  Assemble the quaternion.
%
q = [q0, qx, qy, qz];
%
%  Enforce positive scalar part of the quaternion.
%
indx=find(q0 < 0);
if ~isempty(indx)
  q(indx,:)=-q(indx,:);
end
return
