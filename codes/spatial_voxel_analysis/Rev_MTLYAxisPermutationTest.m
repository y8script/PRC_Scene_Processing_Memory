% In this step, we plotted the distribution of y coordiantes for
% significant vertices of joint representation and subsequent memory in
% surface space.

% In version 2, we distinguished the overlapping certices with joint rep only
% or subsequent memory only vertices and changed the histogram.

% Revision note: this is adapted from Step 58 v2
% 3/18/2026 by Yuetong

clear;
close all;
hemisphere = ["lh","rh"];
roi_name = 'perirhinal';
mean_tsnr = [];

mkdir('imgs/MTLCorrelations_rev');
visual_feature_name = ["Visual"];

for visual_feature_id = 1:1
for hem_id = 1:2
    
    roi_table = readtable(sprintf('./data/nsddata/freesurfer/fsaverage/label/%s.%s_exvivo.thresh.label',hemisphere(hem_id),roi_name),'filetype', 'text'); % lh.perirhinal_exvivo.thresh.label
    roi_vs = roi_table{:,1};
    n_roi = size(roi_vs,1);
    
    
    [vol, M, mr_parms, volsz] = load_mgh(sprintf( 'data/matlab_data/MTLCorrelationInSurface_rev/%s.GroupPositiveSignificance_%s_exvivo.thresh.mgh',hemisphere(hem_id),roi_name));
    vol_2d = squeeze(vol);
    n_voxels = size(vol,1);
    n_sessions = size(vol_2d,2);
    
    jr_vids = find(vol_2d(:,5) == 1) - 1;
    sm_vids = find(vol_2d(:,4) == 1) - 1;
    
    overlap_vids = intersect(jr_vids,sm_vids);
    jronly_vids = setdiff(jr_vids,overlap_vids);
    smonly_vids = setdiff(sm_vids,overlap_vids);
    
    jronly_ycoords = [];
    smonly_ycoords = [];
    overlap_ycoords = [];
    
    for i = 1:size(jronly_vids,1)
        jronly_ycoords(i) = roi_table{roi_table{:,1} == jronly_vids(i),3}; % In RAS coordinate system, the second coordinate (3rd in the table) is anterior/posterior
    end
    
    for i = 1:size(smonly_vids,1)
        smonly_ycoords(i) = roi_table{roi_table{:,1} == smonly_vids(i),3};
    end
  
    for i = 1:size(overlap_vids,1)
        overlap_ycoords(i) = roi_table{roi_table{:,1} == overlap_vids(i),3};
    end
    
%     h = figure();
%     hold on;
%     histogram(smonly_ycoords,'binwidth',1);
%     histogram(jronly_ycoords,'binwidth',1);
%     histogram(overlap_ycoords,'binwidth',1);
    
%     legend(["Subsequent memory","Joint Representation","Overlap"],'best')
%     title(sprintf("%s Y axis distribution",hemisphere(hem_id)))
%     xlabel('Y coordinate (anterior positive)')
%     ylabel('Number of vertex')
    
    max_ycoord = ceil(max([smonly_ycoords, jronly_ycoords]));
    min_ycoord = ceil(min([smonly_ycoords, jronly_ycoords])) - 1;
    
    bins = min_ycoord:1:max_ycoord;
    
    binid_jronly = discretize(jronly_ycoords,bins);
    binid_smonly = discretize(smonly_ycoords,bins);
    binid_overlap = discretize(overlap_ycoords,bins);
    
    disp(mean(jronly_ycoords))
    disp(mean(smonly_ycoords))
    disp(mean(overlap_ycoords))

    bin_num = max_ycoord - min_ycoord;
    
    bincnt_jronly = [];
    bincnt_smonly = [];
    bincnt_overlap = [];
    
    for i = 1:bin_num
        bincnt_jronly(i) = sum(binid_jronly == i);
        bincnt_smonly(i) = sum(binid_smonly == i);
        bincnt_overlap(i) = sum(binid_overlap == i);
    end
    
    h = figure();
    %bar(bins(1:end-1),[bincnt_overlap;bincnt_jronly;bincnt_smonly]','stacked')
    
    hold on;
    
    plt1 = bar(bins(1:end-1),[bincnt_overlap/2;bincnt_jronly]','stacked');
    plt2 = bar(bins(1:end-1),[-bincnt_overlap/2;-bincnt_smonly]','stacked');
    %legend([plt1(1),plt1(2),plt2(2)],["Overlap","Visual Feature Only","Memory Only"],'Location','best')
    legend('Overlap',sprintf('%s Feature Only',visual_feature_name(visual_feature_id)),'','Memory Only');
    plt1(1).FaceColor= [0 0.4470 0.7410];
    plt1(2).FaceColor = [0.8500 0.3250 0.0980];
    plt2(1).FaceColor = [0 0.4470 0.7410];
    plt2(2).FaceColor = [0.9290 0.6940 0.1250];
    xlabel('Y coordinate (anterior positive)')
    ylabel('Number of vertices') 
    % title(sprintf('Spatial distribution in %s PRC',hemisphere(hem_id)));
    
    
    ymax = round(max([bincnt_overlap/2+bincnt_jronly,bincnt_overlap/2+bincnt_smonly]) / 5) *5 + 2;
    
    ylim([-ymax ymax]);
    yticks(-ymax:5:ymax);
    yticklabels([ymax:-5:0, 5:5:ymax]);
    
    exportgraphics(gcf,sprintf('imgs/MTLCorrelations_rev/%s_%s_PRC_SensitivityDistribution.jpg',visual_feature_name(visual_feature_id),hemisphere(hem_id)),"Resolution",360);
end
end