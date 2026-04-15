%% In this step, we plotted the average magnitude of visual and memory
% correlation along the y axis
% Also included a third party function here for plotting confidence
% intervals

% Adapted from step 58 v2

% 5/11/25 by Yuetong Bai

clear;
close all;
hemisphere = ["lh","rh"];
roi_name = 'perirhinal';
mean_tsnr = [];
sig_v = {};
ys = {};
mkdir('./imgs/YAxisPermutation_rev');

% visual_feature_name = ["Face","Body","Place"];

visual_feature_name = ["Visual"];

for visual_feature_id = 1:1

    for hem_id = 1:2

        roi_table = readtable(sprintf('./data/nsddata/freesurfer/fsaverage/label/%s.%s_exvivo.thresh.label',hemisphere(hem_id),roi_name),'filetype', 'text'); % lh.perirhinal_exvivo.thresh.label
        roi_vs = roi_table{:,1};
        n_roi = size(roi_vs,1);

        [vol, M, mr_parms, volsz] = load_mgh(sprintf( 'data/matlab_data/MTLCorrelationInSurface_rev/%s.GroupCorrelationCoefficient_%s_exvivo.thresh.mgh',hemisphere(hem_id),roi_name));
        vol_2d = squeeze(vol);
        n_voxels = size(vol,1);
        n_sessions = size(vol_2d,2);

        corr_table = table;
        corr_table.ycoord = zeros(0);
        corr_table.vcorr = zeros(0);
        corr_table.mcorr = zeros(0);

        for voxel_i = 1:size(roi_table,1)
            vid = roi_table{voxel_i,1} + 1; % There is an offset of 1 between roi table and mgh labels
            corr_table.ycoord(voxel_i) = round(roi_table{voxel_i,3});
            corr_table.vcorr(voxel_i) = vol_2d(vid,5); % or other volumes
            corr_table.mcorr(voxel_i) = vol_2d(vid,4);
        end

        %% Calculating average correlation and plotting distribution

        [G,ys{hem_id}]=findgroups(corr_table.ycoord);
        avgscores_v = tanh(splitapply(@mean,atanh(corr_table.vcorr),G));
        stdscores_v = tanh(splitapply(@std,atanh(corr_table.vcorr),G));
        avgscores_m = tanh(splitapply(@mean,atanh(corr_table.mcorr),G));
        stdscores_m = tanh(splitapply(@std,atanh(corr_table.mcorr),G));

        sig_v{hem_id} = splitapply(@ttest,atanh(corr_table.vcorr),G);
        sig_m{hem_id} = splitapply(@ttest,atanh(corr_table.mcorr),G);
        sig_diff{hem_id} = splitapply(@ttest,atanh(corr_table.vcorr) - atanh(corr_table.mcorr),G);

        h = figure();

        line1 = plot(ys{hem_id},avgscores_v);


        hold on;
        %errorbar(ys,avgscores_v,0.5 * stdscores_v);
        %errorbar(ys,avgscores_m,0.5 * stdscores_m);
        line2 = plot(ys{hem_id},avgscores_m);
        yline(0,'k--');

        %title(sprintf('%s PRC sensitivity along Y Axis',hemisphere(hem_id)));
        xlabel('Y Coordinate');
        ylabel('Average correlation coefficient');

        %fill([ys fliplr(ys)], [(avgscores_v + stdscores_v) fliplr(avgscores_v - stdscores_v)], 'r', 'EdgeColor','none', 'FaceAlpha',0.25)

        %fill([ys ys(end:-1:1)], [(avgscores_v + stdscores_v) (avgscores_v(end:-1:1)- stdscores_v(end:-1:1))], 'r', 'EdgeColor','none', 'FaceAlpha',0.25)

        fill_between(ys{hem_id}, avgscores_v + 0.5 * stdscores_v, avgscores_v - 0.5 * stdscores_v, [], 'FaceColor', 'b', 'EdgeColor','none', 'FaceAlpha',0.25);

        fill_between(ys{hem_id}, avgscores_m + 0.5 * stdscores_m, avgscores_m - 0.5 * stdscores_m, [], 'FaceColor', 'r', 'EdgeColor','none', 'FaceAlpha',0.25);

        % scatter(fitting_table.ycoord,fitting_table.mcorr,'.r');
        %
        % scatter(fitting_table.ycoord,fitting_table.vcorr,'.b');

        for yi = 1:size(ys{hem_id},1)
            if sig_diff{hem_id}(yi)==1
                plot(ys{hem_id}(yi), -0.006, 'k*', 'MarkerSize', 7);
            end
        end

        %legend([line1;line2],["Visual-feature Sensitivity";"Memory Sensitivity"]);
        legend('','',sprintf('%s Feature Sensitivity',visual_feature_name(visual_feature_id)),'Memory Sensitivity');
        saveas(h,sprintf('./imgs/YAxisPermutation_rev/%s_%s_PRC_CorrelationAlongYAxis.jpg',visual_feature_name(visual_feature_id),hemisphere(hem_id)));

        %patch([ys' fliplr(ys)'], [(avgscores_m + stdscores_m)' fliplr(avgscores_m - stdscores_m)'], 'r', 'EdgeColor','none', 'FaceAlpha',0.25)
    end
end

%% Explore polynomial / spline fitting
% scatter(fitting_table.ycoord,fitting_table.vcorr);
% hold on;
% scatter(fitting_table.ycoord,fitting_table.mcorr);
%% Third-party function to fill confidence intervals

function [y1handle, y2handle, h] = fill_between(x, y1, y2, where, varargin)
% function originally written by Ben Vincent, July 2014. Inspired by a
% function of the same name available in the Matplotlib Python library.

% Save current axes so it can't change during runtime
ca = gca;

% Check hold status so we can return things to how they were
initialHoldState = ishold(ca);
hold(ca, 'on');

% Ensure x, y1, y2 are row vectors
if ~isrow(x)
    x=x.';
end
if ~isrow(y1)
    y1=y1.';
end
if ~isrow(y2)
    y2=y2.';
end

% if no 'where' vector is provided...
if isempty(where)
    where = ones(size(x));
end

% if where = 1 then we assume we want to fill all regions
if isequal(where, 1)
    where = ones(size(x));
end

% see if y1 OR y2 are constants
nx = numel(x);
ny1 = numel(y1);
ny2 = numel(y2);
if nx == ny1 || nx == ny2
    %fine
else
    error('Either y1 or y2 have to be the same size as x')
end

if ny1 == 1
    y1 = y1*ones(size(x));
end

if ny2 == 1
    y2 = y2*ones(size(x));
end

%%
% Check to see if 'where' contains just one zone, or many zones. We'll need
% to draw a patch for each zone. We are going to create a vector which will
% take on values of 0 for areas we will not fill, and areas >1 for areas we
% will fill. This vector will be integer valued, the number describing the
% region number.
if where(1)
    region = 1;
else
    region = 0;
end
cat(1) = region;
% Now loop through the remaining entries
for n=2:numel(where)
    if where(n)==1 && where(n-1)==0
        % new region
        region=region+1;
    end
    if where(n)==0
        cat(n)=0;
    else
        cat(n)=region;
    end
end

% Now call the fill function for each
if max(cat)==0
    error('no area to fill');
end
for n = 1:max(cat)
    % ---------------------------------
    h(n) = fill_patch(x, y1, y2, cat == n);
    % ---------------------------------
end


%% Now plot the full x,y1 and x,y2 lines
hold on
%y1handle = plot(x,y1,'k-');
%y2handle = plot(x,y2,'k-');



%% Apply formatting

% cycle through options provided and apply them. These are patch properties
% which are listed here:
% http://www.mathworks.co.uk/help/matlab/ref/patch_props.html
set(h, varargin{:});

% move it to the back
uistack(h, 'bottom')

% return to initial hold state
if initialHoldState==0
    hold(ca, 'off');
end

% make sure none of the fills run over the axes
set(ca,'Layer','top')

end


function h = fill_patch(x, y1, y2, where)
% Draw the filled patch

default_col=[1 0 0];

x =[x(where), fliplr(x(where))];
y =[y1(where), fliplr(y2(where))];

% DRAW THE PATCH --------
h = patch(x, y, default_col);
% -----------------------

end