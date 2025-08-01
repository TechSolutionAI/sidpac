function zmat = plotsurf(xmin,xmax,ap,iap,xlab,ylab,zlab,iv,xo)
%
%  PLOTSURF  Makes three-dimensional surface plots for polynomial models.  
%
%  Usage: zmat = plotsurf(xmin,xmax,ap,iap,xlab,ylab,zlab,iv,xo);
%
%
%  Description:
%
%    Computes and plots a surface based on input
%    independent variable limit vectors xmin and 
%    xmax, using ap and iap to compute output values
%    of zmat.  Inputs xlab, ylab, zlab, iv, and xo are optional.
%
%  Input:
%    
%    xmin = vector of minimum independent variable values.
%    xmax = vector of maximum independent variable values.
%      ap = parameter vector for ordinary polynomial function expansion.
%     iap = vector of integer indices for ordinary polynomial functions.
%    xlab = x axis label (optional, default='x'). 
%    ylab = y axis label (optional, default='y'). 
%    zlab = z axis label (optional, default='z').
%      iv = vector of indices for the two independent variables 
%           to be used for plotting (optional, default=[1,2]).  
%      xo = vector of independent variable values for the nominal point 
%           of the polynomial model expansion (optional, default=[0,0]).
%
%  Output:
%
%    zmat = matrix of model values corresponding to xvec and yvec.
%
%    graphics:
%      3-D plot
%

%
%    Calls:
%      comfun.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      12 Dec 2000 - Created and debugged, EAM.
%      10 Mar 2002 - Repaired comments, EAM.
%      12 Dec 2010 - Added iv option for more than two independent variables, EAM.
%      21 Feb 2011 - Added xo option for polynomial model expansion point specification, EAM.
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
%  Make the nominal independent variable values
%  equal to zero when xo is unspecified.  This 
%  puts all independent variables at the nominal 
%  expansion point except for those specified by iv. 
%
if nargin < 9 || isempty(xo)
  xo=zeros(1,length(xmin));
end
%
if nargin < 8 || isempty(iv)
  iv=[1,2];
end
%
%  Use 20 intervals for each independent variable.
%
m=20;
xvec=[xmin(iv(1))-xo(iv(1)):(xmax(iv(1))-xmin(iv(1)))/m:xmax(iv(1))-xo(iv(1))]';
yvec=[xmin(iv(2))-xo(iv(2)):(xmax(iv(2))-xmin(iv(2)))/m:xmax(iv(2))-xo(iv(2))]';
%
%  Compute the mean values of the 
%  independent variables.  
%
%
%  Compute the model outputs.
%
zmat=zeros(m+1,m+1);
for i=1:m+1,
  for j=1:m+1,
    xc=xo;
    xc(iv(1))=xvec(i);
    xc(iv(2))=yvec(j);
    zmat(i,j)=comfun(xc,ap,iap);
  end
end
%
%  Plot the model output zmat using a 3D surface plot.
%  Use the original values for the independent variables.
%
h=surf(xvec+xo(iv(1)),yvec+xo(iv(2)),zmat');
set(h,'EdgeColor','interp','FaceColor','interp','EdgeAlpha',0.99);
colormap('jet');
%
%  Set view and label axes.
%
grid on;
view(-45,30);
%set(gca,'YLim',[-20,100])
if nargin < 5
  xlabel('x');
else
  xlabel(xlab);
end
if nargin < 6
  ylabel('y');
else
  ylabel(ylab);
end
if nargin < 7
  zlabel('z');
else
  zlabel(zlab);
end
return
