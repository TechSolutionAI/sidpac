function ea = dcm2euler(dcm)
%
%  DCM2EULER  Converts direction cosine matrix dcm to Euler angles. 
%
%  Usage: ea = dcm2euler(dcm);
%
%  Description:
%
%    Computes the Euler angles ea = [phi, the, psi]'
%    from the input direction cosine matrix dcm.  
%
%  Inputs:
%    
%    dcm = direction cosine matrix.
%
%  Output:
%
%     ea = Euler angles = [phi, the, psi]'.
%

%
%    Calls:
%      euler_limit.m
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
if size(dcm,1)~=3 || size(dcm,2)~=3 
  error('Improper dcm input'),
end
ea = zeros(3,1);
ea(1) = atan2(dcm(2,3),dcm(3,3));
ea(2) = -asin(dcm(1,3));
ea(3) = atan2(dcm(1,2),dcm(1,1));
[ea(1),ea(2),ea(3)] = euler_limit(ea(1),ea(2),ea(3));
return
