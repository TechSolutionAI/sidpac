function plotpest(p,serr,xlab,ylab,xtlab,leglab)
%
%  PLOTPEST  Plots parameter estimates and 95 percent confidence intervals.  
%
%  Usage: plotpest(p,serr,xlab,ylab,xtlab,leglab);
%
%  Description:
%
%    Plots parameter estimates p with 95 percent 
%    confidence (2 sigma) error bars based on serr.  
%    Inputs xlab, ylab, xtlab, and leglab are optional.  
%
%  Input:
%    
%        p = vector or matrix of parameter estimates.
%     serr = vector or matrix of estimated parameter standard errors.
%     xlab = x axis label. 
%     ylab = y axis label. 
%    xtlab = matrix of x axis tick label rows.
%   leglab = matrix or cell structure of legend labels.  
%
%  Output:
%
%    graphics:
%      2-D plot
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      02 Mar 2000 - Created and debugged, EAM.
%      04 May 2001 - Added serr bars and legend, EAM.
%      06 Mar 2002 - Repaired axis and tick labeling, EAM.
%      24 Jul 2002 - Modified for multiple parameter set plotting, EAM.
%      30 Nov 2005 - Corrected spacing for multiple parameters, EAM.
%      03 Aug 2008 - Corrected legend input handling, EAM.
%      15 Jul 2011 - Updated x axis tick labeling, EAM.
%      22 Apr 2013 - Enhanced and augmented graphics, EAM.  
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
[n,m]=size(p);
indx=[1:n]';
%
%  For multiple parameter vectors,
%  plot the parameter estimates over a 
%  width along the abscissa given by spread, 
%  with spacing del.  
%
if m > 1
  indx=indx*ones(1,m);
  spread=0.22;
  del=spread/(m-1);
  for k=2:m,
    indx(:,k)=indx(:,k-1)+del;
  end
  indx=indx-spread/2;
end
%
%  Make a new figure window, if necessary.
%
if isempty(get(0,'CurrentFigure'))
  sid_plot_setup;
else
  clf,
end
set(gca,'XTick',[1:1:n]'),
% color=['b';'g';'m';'c';'k';'y'];
% symbol=['v';'o';'d';'^';'s';'*'];
color=[ 'b';'g';'r';'c';'m';'k';'b';'g';...
        'b';'g';'r';'c';'m';'k';'b';'g';...
        'b';'g';'r';'c';'m';'k';'b';'g';...
        'b';'g';'r';'c';'m';'k';'b';'g'];
symbol=['v';'o';'d';'^';'s';'<';'>';'*';...
        'v';'o';'d';'^';'s';'<';'>';'*';...
        'v';'o';'d';'^';'s';'<';'>';'*';...
        'v';'o';'d';'^';'s';'<';'>';'*'];
hold on,
%
%  Draw symbols first.
%
for j=1:n,
  for k=1:m,
    plot(indx(j,k),p(j,k),[color(k,:),symbol(k,:)],...
         'MarkerSize',6,'MarkerFaceColor',color(k,:))
%    legend('Estimate','2-sigma bound',0)
  end
end
%
%  Add 95 percent confidence interval bars.
%
for j=1:n,
  for k=1:m,
    plot([indx(j,k);indx(j,k)],[p(j,k)-2*serr(j,k);p(j,k)+2*serr(j,k)],'r')
    plot(indx(j,k),p(j,k)-2*serr(j,k),'r^',indx(j,k),p(j,k)+2*serr(j,k),...
         'rv','MarkerSize',4,'MarkerFaceColor','r')
  end
end
grid on,
if nargin < 3
  xlab='Index';
end
if nargin < 4
  ylab='Parameter Estimates';
end
%
%  Plot legend.
%
if exist('leglab','var') && ~isempty(leglab)
  legend(leglab);
end
%
%
%  Plot labels.
%
xlabel(xlab);
ylabel(ylab);
v=axis;
axis([0 n+1 v(3) v(4)]);
%
%  MATLAB will use centered integers for the 
%  x axis tick labels by default.
%
if exist('xtlab','var') && ~isempty(xtlab)
  set(gca,'XTickLabel',xtlab);
else
  set(gca,'XTickLabel','');
end
hold off,
box on,
return
