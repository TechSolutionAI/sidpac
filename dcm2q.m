function q = dcm2q(dcm)
%
%  DCM2Q  Converts direction cosine matrix dcm to quaternion q. 
%
%  Usage: q = dcm2q(dcm);
%
%  Description:
%
%    Computes the quaternion q =[q0, qx, qy, qz]'
%    from the input direction cosine matrix dcm.  
%
%  Inputs:
%    
%    dcm = direction cosine matrix.
%
%  Output:
%
%      q = quaternion = [q0, qx, qy, qz]'.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      28 Feb 2017 - Created and debugged, EAM.
%      29 Jan 2018 - Updated to include Beaty algorithm, EAM.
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
%
%  Original algorithm.
%
%  Use the largest element magnitude for required divisions.
%
% q2 = zeros(4,1);
% q2(1) = (1 + dcm(1,1) + dcm(2,2) + dcm(3,3))/4;
% q2(2) = (1 + dcm(1,1) - dcm(2,2) - dcm(3,3))/4;
% q2(3) = (1 - dcm(1,1) + dcm(2,2) - dcm(3,3))/4;
% q2(4) = (1 - dcm(1,1) - dcm(2,2) + dcm(3,3))/4;
% [mq2,indx] = max(q2);
% mq=sqrt(abs(mq2));
% if indx==1
%   q0 = mq;
%   qx = (dcm(2,3) - dcm(3,2))/(4*q0);
%   qy = (dcm(3,1) - dcm(1,3))/(4*q0);
%   qz = (dcm(1,2) - dcm(2,1))/(4*q0);
% elseif indx==2
%   qx = mq;
%   q0 = (dcm(2,3) - dcm(3,2))/(4*qx);
%   qy = (dcm(1,2) + dcm(2,1))/(4*qx);
%   qz = (dcm(1,3) + dcm(3,1))/(4*qx);
% elseif indx==3
%   qy = mq;
%   q0 = (dcm(3,1) - dcm(1,3))/(4*qy);
%   qx = (dcm(1,2) + dcm(2,1))/(4*qy);
%   qz = (dcm(2,3) + dcm(3,2))/(4*qy);
% else
%   qz = mq;
%   q0 = (dcm(1,2) - dcm(2,1))/(4*qz);
%   qx = (dcm(1,3) + dcm(3,1))/(4*qz);
%   qy = (dcm(2,3) + dcm(3,2))/(4*qz);
% end
%
%  Updated algorithm from J. Beaty, 29 December 2017. 
%
%  Define threshold for near zero
%
threshold = 1.0e-15;
%
%  Trace of dcm.
%
tr = dcm(1,1) + dcm(2,2) + dcm(3,3);
%
%  Check for (1+tr) > 0. 
%  If so, q0 is non-zero and can be used to compute the rest of the quaternion. 
%
if ( abs(1+tr) > threshold )
%
%  Compute q0, since (1+tr)>0, resulting in positive sqrt(1+tr)/2 value for q0. 
%  Since dcm is orthogonal, tr is always always >= -1, so sqrt(1+tr) is always real value >=0.
%
  q0 = sqrt( 1+tr ) / 2;
  qx = ( dcm(2,3) - dcm(3,2) )/(4*q0);
  qy = ( dcm(3,1) - dcm(1,3) )/(4*q0);
  qz = ( dcm(1,2) - dcm(2,1) )/(4*q0);	
else
%
%  (1+tr) = 0, so q0 = 0.
%  Quaternion angle is +/- 180 degrees, so unit vector about which that angle is rotated by right hand rule is n = [ q1 q2 q3 ] as is -n = [ -q1 -q2 -q3 ]
% 
%  For this solution, check whether dcm(1,1) > tr or dcm(2,2) > tr, or dcm(3,3) > tr
%  and note that these are strictly "greater than", 
%  not "greater than or equal to" tests.  All of these result in q0 = 0.
%  If dcm(1,1) > tr, then q1 is always >0, and then once computed, can be used to solve for q2 and q3 from off-diagonal terms of the DCM
%  If dcm(2,2) > tr, then q2 is always >0, and then once computed, can be used to solve for q1 and q3 from off-diagonal terms of the DCM
%  If dcm(3,3) > tr, then q3 is always >0, and then once computed, can be used to solve for q1 and q2 from off-diagonal terms of the DCM
%	
  q0 = 0;
%  	
  if ( dcm(1,1) > tr )
%
%  Neither dcm(2,1) nor dcm(3,1) is zero, compute qx, which will be non-zero.
%  The value of dcm(2,2)+dcm(3,3) can be shown to always be < 0 in this situation, 
%  so sqrt gives positive, real, non-zero value.
%
    qx = sqrt( -( dcm(2,2)+dcm(3,3) )/2 ); 
%
%  Compute qy and qz from the off-diagonal elements dcm(1,2) and dcm(1,3) 
%  with the proper polarity preserved, since qx is positive. 
%
    qy = dcm(1,2) / (2*qx);
    qz = dcm(1,3) / (2*qx);
  elseif ( dcm(2,2) > tr )
%
%  Neither dcm(2,1) nor dcm(2,3) is zero, compute qy, which will be non-zero.
%  The value of dcm(1,1)+dcm(3,3) can be shown to always be < 0 in this situation,
%  so sqrt gives positive, real, non-zero value. 
%
    qy = sqrt( -( dcm(1,1)+dcm(3,3) )/2 );
%
%  Compute qx and qz from the off-diagonal elements dcm(2,1) and dcm(2,3) 
%  with the proper polarity preserved, since qy is positive.
%
    qx = dcm(2,1) / (2*qy);
    qz = dcm(2,3) / (2*qy);
  elseif ( dcm(3,3) > tr )
%
%  Neither dcm(3,1) nor dcm(3,2) is zero, compute qz, which will be non-zero.
%
    qz = sqrt( -( dcm(1,1)+dcm(2,2) )/2 ); % dcm(1,1)+dcm(2,2) can be shown to always be < 0 in the situation, so sqrt gives real answerr, and will always be a positive, non-zero number
%
%  Compute qx and q2y from the off-dioganal elements dcm(3,1) and dcm(3,2) 
%  with the proper polarity preserved, since qz is positive.
%
    qx = dcm(3,1) / (2*qz);
    qy = dcm(3,2) / (2*qz);
  else
		error('error in dcm2q.m: could not compute quaternion, q0=0, but neither dcm(1,1) > tr, dcm(2,2) > tr, nor dcm(3,3) > tr was satisfied');
  end
end
%
%  Assemble the quaternion.
%
q = [q0, qx, qy, qz];
%
%  Enforce positive scalar part of the quaternion.
%
if q(1) < 0
  q = -q;
end
return
