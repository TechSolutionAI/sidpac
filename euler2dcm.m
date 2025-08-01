function dcm = euler2dcm(ea)
%
%  EULER2DCM  Converts Euler angles ea to direction cosine matrix dcm. 
%
%  Usage: dcm = euler2dcm(ea);
%
%  Description:
%
%    Computes the direction cosine matrix 
%    from the input Euler angles ea = [phi, the, psi]'.
%
%  Inputs:
%    
%     ea = Euler angles = [phi, the, psi]'.
%
%  Output:
%
%    dcm = direction cosine matrix.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      02 Mar 2017 - Created and debugged, EAM.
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
if length(ea)~=3 
  error('Improper ea input'),
end
dcm = zeros(3,3);
phi = ea(1); the = ea(2); psi = ea(3);
dcm(1,1) = cos(the)*cos(psi);
dcm(1,2) = cos(the)*sin(psi);
dcm(1,3) = -sin(the);
dcm(2,1) = -cos(phi)*sin(psi) + sin(phi)*sin(the)*cos(psi);
dcm(2,2) = cos(phi)*cos(psi) + sin(phi)*sin(the)*sin(psi);
dcm(2,3) = sin(phi)*cos(the);
dcm(3,1) = sin(phi)*sin(psi) + cos(phi)*sin(the)*cos(psi);
dcm(3,2) = -sin(phi)*cos(psi) + cos(phi)*sin(the)*sin(psi);
dcm(3,3) = cos(phi)*cos(the);
return
