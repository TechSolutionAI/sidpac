function [R,Qz,G] = rqzr(Ro,Qzo,xn,zn)
%
%  RQZR  Recursive QR matrix decomposition for least squares.
%
%  Usage: [R,Qz,G] = rqzr(Ro,Qzo,xn,zn);
%
%  Description:
%
%    Computes recursive QR matrix decomposition for least squares, 
%    starting with a previously computed QR decomposition. Additional
%    data for the regressors is xn, and additional data for the 
%    dependent variable is zn.  
%
%  Input:
%    
%     Ro = prior upper triangular matrix.
%    Qzo = prior orthonormal matrix transpose times z.
%     xn = additional row of regressor data.  
%     zn = additional row of dependent variable data.  
%
%  Output:
%
%      R = updated upper triangular matrix.
%     Qz = updated orthonormal matrix transpose times z.
%      G = rotation matrix.  
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      24 Jun 2015 - Created and debugged, EAM.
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
[m,n]=size(Ro);
%
%  Initial setup is:
%
%  [Ro;xn]*p = [Qzo;zn]
%
R=[Ro;xn];
Qz=[Qzo;zn];
G=eye(n+1,n+1);
%
%  Apply Givens rotations to remove 
%  values from the bottom row of R,
%  and collect all rotations in G.
%
for j=1:n
  x=R(:,j);
  if norm([x(j),x(n+1)])>0
    nx=norm([x(j),x(n+1)]);
    c=x(j)/nx;
    s=x(n+1)/nx;
    Gj=eye(n+1,n+1); 
    Gj([j,n+1],[j,n+1])=[c,s;-s,c];
    R=Gj*R;
    Qz=Gj*Qz;
    G=G*Gj';
  end
end
%
%  Trim R to the original size.
%
R=R([1:n],:);
%
%  Do not trim Qz, because the last element
%  of Qz is the residual for this data point.
%
% Qz=Qz([1:n]);
return
