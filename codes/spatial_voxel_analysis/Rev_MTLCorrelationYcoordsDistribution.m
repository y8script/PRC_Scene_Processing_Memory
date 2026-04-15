% In this step, we plotted the distribution of y coordiantes for
% significant vertices of joint representation and subsequent memory in
% surface space.

% In version 2, we distinguished the overlapping certices with joint rep only
% or subsequent memory only vertices and changed the histogram.

% 9/13/24 by Yuetong Bai

clear;
close all;
hemisphere = ["lh","rh"];
roi_name = 'perirhinal';
mean_tsnr = [];

% visual_feature_name = ["Face","Body","Place"];
visual_feature_name = ["Visual"];
for visual_feature_id = 1:1
    for hem_id = 1:2

        roi_table = readtable(sprintf('./data/nsddata/freesurfer/fsaverage/label/%s.%s_exvivo.thresh.label',hemisphere(hem_id),roi_name),'filetype', 'text'); % lh.perirhinal_exvivo.thresh.label
        roi_vs = roi_table{:,1};
        n_roi = size(roi_vs,1);


        [vol, M, mr_parms, volsz] = load_mgh(sprintf( 'data/matlab_data/MTLCorrelationInSurface_rev/%s.GroupPositiveSignificance_%s_exvivo.thresh.mgh',hemisphere(hem_id),roi_name));
        [coeff_vol, ~, ~, ~] = load_mgh(sprintf( 'data/matlab_data/MTLCorrelationInSurface_rev/%s.GroupCorrelationCoefficient_%s_exvivo.thresh.mgh',hemisphere(hem_id),roi_name));

        coeff_vol_2d = squeeze(coeff_vol);

        vol_2d = squeeze(vol);
        n_voxels = size(vol,1);
        n_sessions = size(vol_2d,2);

        jr_vids = find(vol_2d(:,5) == 1) -1;
        sm_vids = find(vol_2d(:,4) == 1) -1;

        overlap_vids = intersect(jr_vids,sm_vids);
        jronly_vids = setdiff(jr_vids,overlap_vids);
        smonly_vids = setdiff(sm_vids,overlap_vids);

        jronly_ycoords = [];
        smonly_ycoords = [];
        overlap_ycoords = [];

        % for i = 1:size(jronly_vids,1)
        %     jronly_ycoords(i) = coeff_vol_2d(jronly_vids(i),1); % In RAS coordinate system, the second coordinate (3rd in the table) is anterior/posterior
        % end
        % 
        % for i = 1:size(smonly_vids,1)
        %     smonly_ycoords(i) = coeff_vol_2d(smonly_vids(i),2);
        % end
        % 
        % for i = 1:size(overlap_vids,1)
        %     overlap_ycoords(i) = coeff_vol_2d(overlap_vids(i),1);
        % end

    for i = 1:size(jronly_vids,1)
        jronly_ycoords(i) = roi_table{roi_table{:,1} == jronly_vids(i),3}; % In RAS coordinate system, the second coordinate (3rd in the table) is anterior/posterior
    end

    for i = 1:size(smonly_vids,1)
        smonly_ycoords(i) = roi_table{roi_table{:,1} == smonly_vids(i),3};
    end

    for i = 1:size(overlap_vids,1)
        overlap_ycoords(i) = roi_table{roi_table{:,1} == overlap_vids(i),3};
    end

    jr_ycoords = [jronly_ycoords overlap_ycoords];
    sm_ycoords = [smonly_ycoords overlap_ycoords];

    disp(mean(jr_ycoords))
    disp(mean(sm_ycoords))
    [h, p] = ttest2(jr_ycoords,sm_ycoords);
    disp(['Reject Decision (h): ' num2str(h)]);
    disp(['p-value: ' num2str(p)]);

    end
end