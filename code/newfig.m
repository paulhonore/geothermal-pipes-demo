function f = newfig(w, h)
%NEWFIG  Invisible white figure of the given pixel size.
f = figure('Visible','off','Color','w','Position',[50 50 w h]);
end
