% In this step, we try to determine whether the vertex clusters of two types of correlations overlap with each other,
% by comparing compared the Euclidian distance in each cluster and the
% distance between the voxels in two clusters

% Revision note: adapted from Step 55
% 3/18/2026 by Yuetong Bai

clear;
hemisphere = ["lh","rh"];

%mkdir('./data/matlab_data/MTLCorrelationInSurface');
roi_name="perirhinal";

cluster_size = 100;

visual_feature_name = ["face","body","place","sub-memory","sum"];

for visual_feature_id = 1:5
    fprintf("Feature: %s \n",visual_feature_name(visual_feature_id))
    for hem_id = 1:2

        [vol, M, mr_parms, volsz] = load_mgh(sprintf('./data/matlab_data/MTLCorrelationInSurface_rev/%s.GroupPositiveCorrelation_%s_exvivo.thresh.mgh',hemisphere(hem_id),roi_name));
        correlation_map = squeeze(vol);

        % Note that the voxel ids from the mgh file and the voxel ids in
        % the label file are not equal; we need to minus 1 when
        % transforming mgh voxel id to label file voxel id

        [min_p, min_vids] = mink(correlation_map,100); % there are actually two columns in min_vids, first column is joint rep correlation, second column is subsequent memory correlation

        min_vids = min_vids - 1; % note that we minus 1 here to vertex ids

        %roi_table = readtable(sprintf('./data/nsddata/freesurfer/fsaverage/label/%s.%s_exvivo.thresh.label',hemisphere(hem_id),roi_name),'filetype', 'text','NumHeaderLines',2); % lh.perirhinal_exvivo.label
        roi_table = readtable(sprintf('./data/nsddata/freesurfer/fsaverage/label/%s.%s_exvivo.thresh.label',hemisphere(hem_id),roi_name),'filetype', 'text'); % lh.perirhinal_exvivo.thresh.label
        roi_table.Properties.VariableNames = {'vertex_id','R_coord','A_coord','S_coord','unknown'};

        for i = 1:size(min_vids,1)
            coords_1(i,:) = roi_table{roi_table{:,'vertex_id'} == min_vids(i,visual_feature_id),2:4};
            coords_2(i,:) = roi_table{roi_table{:,'vertex_id'} == min_vids(i,4),2:4};
        end

        dist_matrix_1 = [];
        dist_matrix_2 = [];
        dist_matrix_cross = [];

        for i1 = 1:cluster_size
            for i2 = 1:i1
                dist_matrix_1(i1,i2) = sqrt(sum((coords_1(i1,:) - coords_1(i2,:)).^2));
                dist_matrix_1(i2,i1) = dist_matrix_1(i1,i2);
            end
        end

        for i1 = 1:cluster_size
            for i2 = 1:i1
                dist_matrix_2(i1,i2) = sqrt(sum((coords_2(i1,:) - coords_2(i2,:)).^2));
                dist_matrix_2(i2,i1) = dist_matrix_2(i1,i2);
            end
        end

        for i1 = 1:cluster_size
            for i2 = 1:cluster_size
                dist_matrix_cross(i1,i2) = sqrt(sum((coords_1(i1,:) - coords_2(i2,:)).^2));
            end
        end

        disp("Mean distances:")

        disp(sum(sum(dist_matrix_1)) / (cluster_size * cluster_size - cluster_size));
        disp(sum(sum(dist_matrix_2)) / (cluster_size * cluster_size - cluster_size));
        disp(sum(sum(dist_matrix_cross)) / (cluster_size * cluster_size));

        lower_tri_mask_inclusive = tril(true(cluster_size));
        lower_tri_mask_exclusive = tril(true(cluster_size), -1);

        % dist_1_vector = dist_matrix_1(lower_tri_mask_exclusive);
        % dist_2_vector = dist_matrix_2(lower_tri_mask_exclusive);
        % dist_cross_vector = dist_matrix_cross(lower_tri_mask_inclusive);
        %
        % [h1 p1] = ttest2(dist_1_vector,dist_cross_vector);
        % [h2 p2] = ttest2(dist_2_vector,dist_cross_vector);
        % [h3 p3] = ttest2(dist_1_vector,dist_2_vector);

        mean_dist_1 = sum(dist_matrix_1,1) / (cluster_size - 1);
        mean_dist_2 = sum(dist_matrix_2,1) / (cluster_size - 1);
        mean_dist_cross = sum(dist_matrix_cross,1) / (cluster_size);

        [h1 p1 ci1 stats1] = ttest2(mean_dist_1,mean_dist_cross);
        [h2 p2 ci2 stats2] = ttest2(mean_dist_2,mean_dist_cross);
        [h3 p3 ci3 stats3] = ttest2(mean_dist_1,mean_dist_2);

        disp('Distance in cluster 1 vs distance across clusters')
        disp(p1);
        disp(stats1.tstat);
        disp(stats1.df);
        disp('Distance in cluster 2 vs distance across clusters')
        disp(p2);
        disp(stats2.tstat);
        disp(stats2.df);
        disp('Distance in cluster 1 vs distance in cluster 2')
        disp(p3);
        disp(stats3.tstat);
        disp(stats3.df);

    end

end