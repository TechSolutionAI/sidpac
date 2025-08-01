function [Q1,R1,G] = rqr(Q,R,xa)
%
%  RQR  Recursive QR matrix decomposition.
%
%  Usage: [Q1,R1,G] = rqr(Q,R,xa);
%
%  Description:
%
%    Computes recursive QR matrix decomposition, starting
%    with a previously computed QR decomposition, as follows:
%
%    [Q,R] = qr(x,0);  (produces economy size QR decomposition)
%
%    [Q1,R1] = rqr(Q,R,xa) = qr([x;xa],0);
%
%    where xa is an additional row of data added 
%    to the original x matrix.  
%
%  Input:
%    
%     Q = prior orthonormal matrix.
%     R = prior upper triangular matrix.
%    xa = additional row of data.  
%
%  Output:
%
%    Q1 = updated orthonormal matrix.
%    R1 = updated upper triangular matrix.
%     G = rotation matrix.  
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      06 Apr 2015 - Created and debugged, EAM.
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
[m,n]=size(Q);
%
%  Initial setup is:
%
%  [Q,zeros(m,1);zeros(1,n),1]*[R;xa] = [x;xa]
%
Q1=[Q,zeros(m,1);zeros(1,n),1];
R1=[R;xa];
G=eye(n+1,n+1);
%
%  Apply Givens rotations to remove 
%  values from the bottom row of R1,
%  and collect all rotations in G.
%
for j=1:n
  x=R1(:,j);
  if norm([x(j),x(n+1)])>0
    c=x(j)/norm([x(j),x(n+1)]);
    s=-x(n+1)/norm([x(j),x(n+1)]);
    Gj=eye(n+1,n+1); 
    Gj([j,n+1],[j,n+1])=[c,s;-s,c];
    R1=Gj'*R1;
    Q1=Q1*Gj;
    G=G*Gj;
  end
end
%
%  Trim Q1 and R1 to economy size.
%
Q1=Q1(:,[1:n]);
R1=R1([1:n],:);
return
