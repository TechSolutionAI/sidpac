function [reg,cor,corlm] = regcor(x,lplot,ctr)
%
%  REGCOR  Computes and displays pairwise regressor correlations.  
%
%  Usage: [reg,cor,corlm] = regcor(x,lplot,ctr);
%
%  Description:
%
%    Computes normalized regressor correlation matrix 
%    from the input regressor matrix x and finds
%    the highest pairwise correlations between regressors.  
%    Input ctr determines whether the regressors are centered 
%    about the mean value (ctr=0) or the initial value (ctr=1, default).  
%    The correlation matrix is an indication of the conditioning of
%    the least squares linear regression parameter estimation problem.  
%    Each row of output reg contains the indices of the
%    correlated regressors (same as their column number in x), 
%    and cor is a vector of pairwise correlations.
%    Output corlm is the regressor pairwise correlation matrix.
%    Pairwise correlations are ranked in descending 
%    absolute value and are output to the screen.  
%    This routine works for real or complex data.  
%
%  Input:
%    
%      x = matrix of column regressors.
%  lplot = plot flag (optional):
%          = 0 for no plots (default)
%          = 1 for plots
%    ctr = regressor centering option (optional):
%          = 0 for mean value centering
%          = 1 for initial value centering (default)
%
%  Output:
%
%      reg = matrix of indices for the pairwise correlated regressors (in each row). 
%      cor = pairwise correlation values in descending absolute value, 
%            for the regressor indices in the corresponding row of reg.
%    corlm = normalized regressor correlation matrix.
%

%
%    Calls:
%      corx.m
%      regcor_plot.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      16 Dec 1998 - Created and debugged, EAM.
%      20 Jan 2001 - Added correlation ranking printed output, EAM.
%      12 Jun 2011 - Updated sorting code and added graphic output, EAM.
%      23 Apr 2017 - Changed default call to corx.m to use mean value centering, EAM.
%      21 Nov 2017 - Added ctr input, EAM.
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
%  Centering option.
%
if nargin < 3 || isempty(ctr)
  ctr=1;
else
  if ctr~=1
    ctr=0;
  end
end
%
%  Plot option.
%
if nargin < 2 || isempty(lplot)
  lplot=0;
end
corlm=corx(x,ctr);
n=length(diag(corlm));
if n <= 1
  cor=1;
  reg=[1,1];
  return
end
%
%  Plot the pairwise correlations.  
%
if lplot==1
  figH=figure('Units','Normalized','Position',[0.503 0.427 0.492 0.480]);
  dx=0.05;
  dy=0.04;
  bwid=0.08;
  bhgt=0.05;
  lwid=bwid/2;
  lhgt=0.03;
%
%  Store the regressor matrix x for
%  callbacks associated with pushbuttons.
%
  guidata(figH,x);
%
%  Regressor labels.
%
  for i=1:n,
    uicontrol('Parent',figH,'Style','text','String',['X',num2str(i)],...
              'Units','Normalized','Position',[bwid/4+i*dx+i*bwid/2 1-dy lwid lhgt]);
    uicontrol('Parent',figH,'Style','text','String',['X',num2str(i)],...
              'Units','Normalized','Position',[bwid/4 1-i*(dy+bhgt)-bhgt/4 lwid lhgt]);
  end
%
%  Regressor pairwise correlation pushbuttons.
%
  for i=1:n,
    for j=1:n,
      h=uicontrol('Parent',figH,'Style','pushbutton','String',num2str(round(1000*corlm(i,j))/1000),...
                  'Units','Normalized','Position',[j*dx+j*bwid/2 1-i*(dy+bhgt)-bhgt/2 bwid bhgt],...
                  'Tag',[num2str(i),num2str(j)],'Callback',@regcor_plot);
%
%  Set the correlation value text to red, if any off-diagonal 
%  absolute correlation is above 0.9.  
%
      if abs(str2double(get(h,'String'))) >= 0.9 && i~=j
        set(h,'ForegroundColor',[1 0 0]),
      end
    end
  end
end
%
%  First record all distinct regressor correlations.
%  Use tmp to hold absolute value of the regressor correlations,
%  for use in sorting.  
%
nc=n*(n-1)/2;
tmp=zeros(nc,1);
cor=zeros(nc,1);
reg=zeros(nc,2);
cnt=1;
for i=1:n-1,
  for j=i+1:n,
    tmp(cnt)=abs(corlm(i,j));
    cor(cnt)=corlm(i,j);
    reg(cnt,:)=[i,j];
    cnt=cnt+1;
  end
end
%
%  Sort the regressor correlations.
%
[~,indx]=sort(tmp,1,'descend');
cor=cor(indx);
reg=reg(indx,:);
%
%  Print out the results.
%
fprintf('\n\n  Reg. No.    Reg. No.     Correlation\n')
fprintf('  --------    --------     -----------\n')
for i=1:nc,
  if cor(i) < 0.0
    fprintf('     %2i         %2i          %6.4f \n',reg(i,1),reg(i,2),cor(i))
  else
    fprintf('     %2i         %2i           %6.4f \n',reg(i,1),reg(i,2),cor(i))
  end
end
fprintf('\n')
return
end
%
%  Plotting routine for the regcor.m GUI.
%
function regcor_plot(hObject,eventdata,handles)
%
%  REGCOR_PLOT  Makes regressor correlation plots.
%
%  Calling program: regcor.m
%
%  Usage: regcor_plot;
%
%  Description:
%
%    Makes correlation plots for selected regressors.
%
%  Input:
%    
%    x = matrix of regressors stored in user data for the callback object.
%
%  Output:
%
%    2-D plots
%

%
%    Calls:
%      sid_plot_setup.m
%      cmpsigs.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      13 Jun 2011 - Created and debugged, EAM.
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
figure('Name','Regressor Correlation Plot');
x=guidata(gcbf);
lab=get(hObject,'Tag');
labnum=str2double(lab);
i=floor(labnum/10);
j=mod(labnum,10);
%
%  Comparison plot for off-diagonal pushbuttons.
%
sid_plot_setup,
if i~=j
  [xs,scale]=cmpsigs([1:size(x,1)]',x(:,[i,j]),1);
%
%  Add the legend to the plot.
%
  legend(['X',lab(1)],['X',lab(2)]),
else
%
%  Plot regressors for diagonal pushbuttons.
%
  plot([1:size(x,1)]',x(:,[1:j])),
  grid on,
%
%  Add the legend to the plot.
%
  legcmd=['legend(''X1'''];
  for k=2:j,
    legcmd=[legcmd,',''X',num2str(k),''''];
  end
  legcmd=[legcmd,');'];
  eval(legcmd);
end
xlabel('index'),
%
%  Plot title shows the maneuver length.
%
title('Regressor Correlation Plot','FontAngle','italic');
return
end
