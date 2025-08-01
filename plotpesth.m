function plotpesth(ph,seh,th,pref,xlab,ylab,leglab)
%
%  PLOTPESTH  Plots parameter estimate history with 95 percent confidence intervals.  
%
%  Usage: plotpesth(ph,seh,th,pref,xlab,ylab,leglab);
%
%  Description:
%
%    Plots history of parameter estimates ph with 95 percent 
%    confidence (2 sigma) error bars based on seh.  
%    Optional vector input th, normally estimation times, 
%    is used for the abscissa on the plot.  Option input pref
%    is a scalar or vector of reference parameter values, used for comparison.  
%    Inputs xlab, ylab, xtlab, and leglab are optional labels.  
%
%  Input:
%    
%       ph = vector history of parameter estimates.
%      seh = vector history of estimated parameter standard errors.
%       th = vector of parameter estimation times or sequence numbers.
%     pref = scalar or vector of reference parameter values.  
%     xlab = x axis label. 
%     ylab = y axis label. 
%   leglab = matrix or cell structure of legend labels.  
%
%  Output:
%
%    graphics:
%      2-D plot
%

%
%    Calls:
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      28 Jun 2008 - Created and debugged, EAM.
%      19 Jul 2008 - Modified input pref to allow vectors, EAM.
%      03 Aug 2008 - Corrected legend input handling, EAM.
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
%  Plot only one parameter history at a time.
%  Call this routine repeatedly for more than one parameter history.  
%
ph=cvec(ph);
if ~isempty(seh)
  seh=cvec(seh);
end
n=length(ph);
if nargin < 3 || isempty(th)
  th=[1:n]';
  xlab='index';
end
if nargin < 4
  pref=[];
end
if length(pref) ~= length(ph)
  if ~isempty(pref)
    pref=pref(1)*ones(length(ph),1);
  end
else
  pref=cvec(pref);
end
if nargin < 5 || isempty(xlab)
  xlab='time (s)';
end
if nargin < 6 || isempty(ylab)
  ylab='Parameter Estimates';
end
%
%  Make a new figure window, if necessary.
%
if isempty(get(0,'CurrentFigure'))
  sid_plot_setup;
else
  clf,
end
color=['b';'g';'m';'c';'k';'y'];
symbol=['v';'o';'d';'^';'s';'*'];
hold on,
%
%  Plot the reference parameter value first.
%
if ~isempty(pref)
  plot(th,pref,'g--','LineWidth',1.5),
end
%
%  Plot the parameter history with markers next.  
%
for i=1:n
  plot(th(i),ph(i),['b','v'],'MarkerSize',6,'MarkerFaceColor','b'),
end
%
%  Add the connecting line between parameter history markers.
%
plot(th,ph,'k'),
%
%  Add 95 percent confidence interval bars.
%
if ~isempty(seh)
  for i=1:n,
    plot([th(i);th(i)],[ph(i)-2*seh(i);ph(i)+2*seh(i)],'r','LineWidth',1.5)
    plot(th(i),ph(i)-2*seh(i),'r^',th(i),ph(i)+2*seh(i),'rv','MarkerSize',3)
  end
end
grid on,
%
%  Plot legend.
%
if exist('leglab','var') && ~isempty(leglab)
  legend(leglab);
end
% [m,n]=size(leglab);
%
%  Make sure that if the legend labels are supplied in a 
%  cell structure, that cell structure is a column of cells.
%
%   if iscell(leglab) & (n > m)
%     leglab=leglab';
%     m=n;
%   end
%   legstr=['legend(''',char(leglab(1,:))];
%   if m > 1
%     for k=2:m,
%       legstr=[legstr,''',''',char(leglab(k,:))];
%     end
%   end
%   legstr=[legstr,''',0)'];
%   eval(legstr);
% end
%
%  Plot labels.
%
xlabel(xlab);
ylabel(ylab);
hold off,
box on,
return
