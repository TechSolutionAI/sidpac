function [phi,the,psi] = euler_limit(phio,theo,psio)
%
%  EULER_LIMIT  Limits Euler angles to defined ranges.  
%
%  Usage: [phi,the,psi] = euler_limit(phio,theo,psio);
%
%  Description:
%
%    Limits input Euler angles phio, theo, and psio
%    to defined ranges, so that each aircraft 
%    attitude is associated with a unique 
%    Euler angle description, [phi, the, psi].
%    Euler angles are for the yaw-pitch-roll sequence.  
%    If phio, theo, and psio are vectors, then 
%    phi, the, and psi are vectors.  
%
%  Input:
%    
%    phio = original Euler roll angle, rad.
%    theo = original Euler pitch angle, rad.
%    psio = original Euler yaw angle, rad.
%
%  Output:
%
%     phi = Euler roll angle limited to defined range, rad.
%     the = Euler pitch angle limited to defined range, rad.
%     psi = Euler yaw angle limited to defined range, rad.
%

%
%    Calls:
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      05 Sep 2008 - Created and debugged, EAM.
%      27 Mar 2012 - Corrected vector operations and large angle errors, EAM.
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
phio=cvec(phio);
theo=cvec(theo);
psio=cvec(psio);
%
%  Vector length check.
%
if length(phio)~=length(theo) || length(theo)~=length(psio) || length(phio)~=length(psio)
  error('Improper input vector lengths')
end
%
%  -pi <= phi < pi
%
phi=phio;
indx=find(phi < -pi);
if ~isempty(indx)
  phi(indx) = phi(indx) + ceil(abs(phi(indx)+pi)/(2*pi))*2*pi;
end
%
%  Enforce upper limit.
%
indx=find(phi >= pi);
if ~isempty(indx)
  phi(indx) = phi(indx) - ceil((phi(indx)-pi)/(2*pi))*2*pi;
end
%
%  -pi/2 <= the < pi/2
%
the=theo;
indx=find(the < -pi/2);
if ~isempty(the)
  the(indx) = the(indx) + ceil(abs(the(indx)+pi/2)/pi)*pi;
end
%
%  Enforce upper limit.
%
indx=find(the >= pi/2);
if ~isempty(indx)
  the(indx) = the(indx) - ceil((the(indx)-pi/2)/pi)*pi;
end
%
%  0 <= psi < 2*pi
%
psi=psio;
%
%  Heading angle must be positive.
%
indx=find(psio < 0);
if ~isempty(indx)
  psi(indx) = psi(indx) + ceil(abs(psi(indx))/(2*pi))*2*pi;
end
%
%  Enforce upper limit.
%
indx=find(psi >= 2*pi);
if ~isempty(indx)
  psi(indx) = psi(indx) - ceil((psi(indx)-2*pi)/(2*pi))*2*pi;
end
return
