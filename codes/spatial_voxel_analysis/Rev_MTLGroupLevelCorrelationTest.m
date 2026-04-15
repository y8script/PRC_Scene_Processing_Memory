% In this step, we conduct a voxel-wise correlation analyses between PRC /
% PHC and (1) joint feature representation (2) subsequent memory outcome to
% see whether difrerent voxels correlates with different outcome variables
% Note: In this version, the correlation analyses is conducted on the
% activation data based on the fsaverage space.

% Note 2: In this step, we conduct a group-level permutation test to analyze for
% each voxel whether the correlation is in the top end of the simulated
% distribution.

% Note 3: This version is transformed to a function form for offline
% running on the server for labels generated from aparc annotation file. (through mri_annotation2label)

% Revision note: this is adapted from Step 54 (annot function version) to
% generate resutls for revision

% 3/12/26 by Yuetong Bai
clear;

annot_label_name = 'perirhinal_exvivo.thresh';

hemisphere = ["lh","rh"];

mkdir('./data/matlab_data/MTLCorrelationInSurface_rev');

for hem_id = 1:2
    
    corrs_1_real = [];
    corrs_2_real = [];
    corrs_3_real = [];
    corrs_4_real = [];
    corrs_5_real = [];

    corrs_1_shuffle = [];
    corrs_2_shuffle = [];
    corrs_3_shuffle = [];
    corrs_4_shuffle = [];
    corrs_5_shuffle = [];

    for subj_id = 1:8
        
        
        [vol, M, mr_parms, volsz] = load_mgh(sprintf('./data/matlab_data/MTLActivationInSurface/%s.AllExtraTrials_subj%02d.mgh',hemisphere(hem_id),subj_id));
        fs_activations = squeeze(vol);
        
        %roi_table = readtable(sprintf('./data/nsddata/freesurfer/fsaverage/label/%s.%s_exvivo.thresh.label',hemisphere(hem_id),roi_name),'filetype', 'text','NumHeaderLines',2); % lh.perirhinal_exvivo.label
        %roi_table = readtable(sprintf('./data/nsddata/freesurfer/fsaverage/label/annotlabels/%s.%s.label',hemisphere(hem_id),annot_label_name),'filetype', 'text'); % lh.perirhinal_exvivo.thresh.label
        roi_table = readtable(sprintf('./data/nsddata/freesurfer/fsaverage/label/%s.%s.label',hemisphere(hem_id),annot_label_name),'filetype', 'text'); % lh.perirhinal_exvivo.thresh.label
        roi_vs = roi_table{:,1};
        
        roi_activations = fs_activations(roi_vs,:);
        
        fprintf("subj%02d %s Loaded \n",subj_id,hemisphere(hem_id));
        load(sprintf('data/matlab_data/extra_vector/ExtraSumVectors_subj%02d_newtrials_rev.mat',subj_id));
        load(sprintf("./data/matlab_data/extra_trials/ExtraTrialsAndTags_subj%02d.mat",subj_id));
        
        [corrs_1_real(subj_id,:) p_1] = corr(roi_activations',sum_vector_face','rows','complete');
        [corrs_2_real(subj_id,:) p_2] = corr(roi_activations',sum_vector_person','rows','complete');
        [corrs_3_real(subj_id,:) p_3] = corr(roi_activations',sum_vector_place','rows','complete');
        [corrs_4_real(subj_id,:) p_4] = corr(roi_activations',extra_first_2ndcorrect_tags','rows','complete');
        [corrs_5_real(subj_id,:) p_5] = corr(roi_activations',sum_of_sum_vector','rows','complete');
        
        for num_iter = 1:1000
            roi_activations_shuffle = roi_activations(:,randperm(size(roi_activations,2)));
            [corrs_1_shuffle(subj_id,num_iter,:) p_1] = corr(roi_activations_shuffle',sum_vector_face','rows','complete');
            [corrs_2_shuffle(subj_id,num_iter,:) p_2] = corr(roi_activations_shuffle',sum_vector_person','rows','complete');
            [corrs_3_shuffle(subj_id,num_iter,:) p_3] = corr(roi_activations_shuffle',sum_vector_place','rows','complete');
            [corrs_4_shuffle(subj_id,num_iter,:) p_4] = corr(roi_activations_shuffle',extra_first_2ndcorrect_tags','rows','complete');
            [corrs_5_shuffle(subj_id,num_iter,:) p_5] = corr(roi_activations_shuffle',sum_of_sum_vector','rows','complete');
        end
        
        %         disp("Start Saving...")
        %
        %         out_corrs_volume(:,:,:,1) = reshape(corrs_1,[n_voxels,1,1]);
        %         out_corrs_volume(:,:,:,2) = reshape(corrs_2,[n_voxels,1,1]);
        %         out_corrs_volume(:,:,:,3) = reshape(corrs_3,[n_voxels,1,1]);
        %
        %         save_mgh(out_corrs_volume,sprintf('./data/matlab_data/MTLCorrelationInSurface/%s.Corrs_subj%02d.mgh',hemisphere(hem_id),subj_id),M,mr_parms);
        %
        %         out_ps_volume(:,:,:,1) = reshape(p_1,[n_voxels,1,1]);
        %         out_ps_volume(:,:,:,2) = reshape(p_2,[n_voxels,1,1]);
        %         out_ps_volume(:,:,:,3) = reshape(p_3,[n_voxels,1,1]);
        %
        %         save_mgh(out_ps_volume,sprintf('./data/matlab_data/MTLCorrelationInSurface/%s.Ps_subj%02d.mgh',hemisphere(hem_id),subj_id),M,mr_parms);
        %
        %         out_sig_volume(:,:,:,1) = reshape(sig_1,[n_voxels,1,1]);
        %         out_sig_volume(:,:,:,2) = reshape(sig_2,[n_voxels,1,1]);
        %         out_sig_volume(:,:,:,3) = reshape(sig_3,[n_voxels,1,1]);
        %
        %         save_mgh(out_sig_volume,sprintf('./data/matlab_data/MTLCorrelationInSurface/%s.Sig05_subj%02d.mgh',hemisphere(hem_id),subj_id),M,mr_parms);
        %
    end
    
    corrs_1_real_avg = mean(atanh(corrs_1_real),1);
    
    corrs_1_shuffle_avg = squeeze(mean(atanh(corrs_1_shuffle),1));
    
    corrs_2_real_avg = mean(atanh(corrs_2_real),1);
    
    corrs_2_shuffle_avg = squeeze(mean(atanh(corrs_2_shuffle),1));

    corrs_3_real_avg = mean(atanh(corrs_3_real),1);
    
    corrs_3_shuffle_avg = squeeze(mean(atanh(corrs_3_shuffle),1));

    corrs_4_real_avg = mean(atanh(corrs_4_real),1);
    
    corrs_4_shuffle_avg = squeeze(mean(atanh(corrs_4_shuffle),1));

    corrs_5_real_avg = mean(atanh(corrs_5_real),1);
    
    corrs_5_shuffle_avg = squeeze(mean(atanh(corrs_5_shuffle),1));

    corrs_1_posp = [];
    corrs_1_negp = [];
    corrs_2_posp = [];
    corrs_2_negp = [];
    corrs_3_posp = [];
    corrs_3_negp = [];
    corrs_4_posp = [];
    corrs_4_negp = [];
    corrs_5_posp = [];
    corrs_5_negp = [];    

    for voxel_id = 1:size(corrs_1_real,2)
        
        permutated_avgs = corrs_1_shuffle_avg(:,voxel_id);
        cutoff = corrs_1_real_avg(voxel_id);
        
        corrs_1_posp(voxel_id) = nnz(cutoff < permutated_avgs)/numel(permutated_avgs);
        corrs_1_negp(voxel_id) = nnz(cutoff > permutated_avgs)/numel(permutated_avgs);
        
    end
    
    for voxel_id = 1:size(corrs_2_real,2)
        
        permutated_avgs = corrs_2_shuffle_avg(:,voxel_id);
        cutoff = corrs_2_real_avg(voxel_id);
        
        corrs_2_posp(voxel_id) = nnz(cutoff < permutated_avgs)/numel(permutated_avgs);
        corrs_2_negp(voxel_id) = nnz(cutoff > permutated_avgs)/numel(permutated_avgs);
        
    end

    for voxel_id = 1:size(corrs_3_real,2)
        
        permutated_avgs = corrs_3_shuffle_avg(:,voxel_id);
        cutoff = corrs_3_real_avg(voxel_id);
        
        corrs_3_posp(voxel_id) = nnz(cutoff < permutated_avgs)/numel(permutated_avgs);
        corrs_3_negp(voxel_id) = nnz(cutoff > permutated_avgs)/numel(permutated_avgs);
        
    end

    for voxel_id = 1:size(corrs_4_real,2)
        
        permutated_avgs = corrs_4_shuffle_avg(:,voxel_id);
        cutoff = corrs_4_real_avg(voxel_id);
        
        corrs_4_posp(voxel_id) = nnz(cutoff < permutated_avgs)/numel(permutated_avgs);
        corrs_4_negp(voxel_id) = nnz(cutoff > permutated_avgs)/numel(permutated_avgs);
        
    end

    for voxel_id = 1:size(corrs_5_real,2)
        
        permutated_avgs = corrs_5_shuffle_avg(:,voxel_id);
        cutoff = corrs_5_real_avg(voxel_id);
        
        corrs_5_posp(voxel_id) = nnz(cutoff < permutated_avgs)/numel(permutated_avgs);
        corrs_5_negp(voxel_id) = nnz(cutoff > permutated_avgs)/numel(permutated_avgs);
        
    end

    corrs_1_posp_v = ones([volsz(1),1]);
    corrs_1_negp_v = ones([volsz(1),1]);
    corrs_2_posp_v = ones([volsz(1),1]);
    corrs_2_negp_v = ones([volsz(1),1]);
    corrs_3_posp_v = ones([volsz(1),1]);
    corrs_3_negp_v = ones([volsz(1),1]);
    corrs_4_posp_v = ones([volsz(1),1]);
    corrs_4_negp_v = ones([volsz(1),1]);
    corrs_5_posp_v = ones([volsz(1),1]);
    corrs_5_negp_v = ones([volsz(1),1]);
    
    corrs_1_coeff_v = ones([volsz(1),1]);
    corrs_2_coeff_v = ones([volsz(1),1]);
    corrs_3_coeff_v = ones([volsz(1),1]);
    corrs_4_coeff_v = ones([volsz(1),1]);
    corrs_5_coeff_v = ones([volsz(1),1]);

    % Note that we add index by one when generating the output to mgh file;
    % this seem to be the correct indexing (mgh starts at 0?)
    
    for voxel_id = 1:size(roi_table,1)
        corrs_1_posp_v(roi_table{voxel_id,1}+1) = corrs_1_posp(voxel_id);
        corrs_1_negp_v(roi_table{voxel_id,1}+1) = corrs_1_negp(voxel_id);
        corrs_2_posp_v(roi_table{voxel_id,1}+1) = corrs_2_posp(voxel_id);
        corrs_2_negp_v(roi_table{voxel_id,1}+1) = corrs_2_negp(voxel_id);
        corrs_3_posp_v(roi_table{voxel_id,1}+1) = corrs_3_posp(voxel_id);
        corrs_3_negp_v(roi_table{voxel_id,1}+1) = corrs_3_negp(voxel_id);  
        corrs_4_posp_v(roi_table{voxel_id,1}+1) = corrs_4_posp(voxel_id);
        corrs_4_negp_v(roi_table{voxel_id,1}+1) = corrs_4_negp(voxel_id);
        corrs_5_posp_v(roi_table{voxel_id,1}+1) = corrs_5_posp(voxel_id);
        corrs_5_negp_v(roi_table{voxel_id,1}+1) = corrs_5_negp(voxel_id);

        corrs_1_coeff_v(roi_table{voxel_id,1}+1) = corrs_1_real_avg(voxel_id);
        corrs_2_coeff_v(roi_table{voxel_id,1}+1) = corrs_2_real_avg(voxel_id);
        corrs_3_coeff_v(roi_table{voxel_id,1}+1) = corrs_3_real_avg(voxel_id);
        corrs_4_coeff_v(roi_table{voxel_id,1}+1) = corrs_4_real_avg(voxel_id);
        corrs_5_coeff_v(roi_table{voxel_id,1}+1) = corrs_5_real_avg(voxel_id);
    end
    
    out_volume = [];
    out_volume(:,:,:,1) = reshape(corrs_1_posp_v,[volsz(1),1,1]);
    out_volume(:,:,:,2) = reshape(corrs_2_posp_v,[volsz(1),1,1]);
    out_volume(:,:,:,3) = reshape(corrs_3_posp_v,[volsz(1),1,1]);
    out_volume(:,:,:,4) = reshape(corrs_4_posp_v,[volsz(1),1,1]);
    out_volume(:,:,:,5) = reshape(corrs_5_posp_v,[volsz(1),1,1]);
    
    save_mgh(out_volume,sprintf('./data/matlab_data/MTLCorrelationInSurface_rev/%s.GroupPositiveCorrelation_%s.mgh',hemisphere(hem_id),annot_label_name),M,mr_parms);
    
    out_volume = [];
    out_volume(:,:,:,1) = reshape(corrs_1_negp_v,[volsz(1),1,1]);
    out_volume(:,:,:,2) = reshape(corrs_2_negp_v,[volsz(1),1,1]);
    out_volume(:,:,:,3) = reshape(corrs_3_negp_v,[volsz(1),1,1]);
    out_volume(:,:,:,4) = reshape(corrs_4_negp_v,[volsz(1),1,1]);
    out_volume(:,:,:,5) = reshape(corrs_5_negp_v,[volsz(1),1,1]);

    save_mgh(out_volume,sprintf('./data/matlab_data/MTLCorrelationInSurface_rev/%s.GroupNegativeCorrelation_%s.mgh',hemisphere(hem_id),annot_label_name),M,mr_parms);

    out_volume = [];
    out_volume(:,:,:,1) = reshape(corrs_1_coeff_v,[volsz(1),1,1]);
    out_volume(:,:,:,2) = reshape(corrs_2_coeff_v,[volsz(1),1,1]);    
    out_volume(:,:,:,3) = reshape(corrs_3_coeff_v,[volsz(1),1,1]);
    out_volume(:,:,:,4) = reshape(corrs_4_coeff_v,[volsz(1),1,1]);
    out_volume(:,:,:,5) = reshape(corrs_5_coeff_v,[volsz(1),1,1]); 

    save_mgh(out_volume,sprintf('./data/matlab_data/MTLCorrelationInSurface_rev/%s.GroupCorrelationCoefficient_%s.mgh',hemisphere(hem_id),annot_label_name),M,mr_parms);


end
disp('Part 1 finished...')

%% From P value file, get significance value (p < 0.05 is significant for now)

for hem_id = 1:2
    [vol, M, mr_parms, volsz] = load_mgh(sprintf('./data/matlab_data/MTLCorrelationInSurface_rev/%s.GroupPositiveCorrelation_%s.mgh',hemisphere(hem_id),annot_label_name));
    vol_sig = double(vol < 0.05);
    save_mgh(vol_sig,sprintf('./data/matlab_data/MTLCorrelationInSurface_rev/%s.GroupPositiveSignificance_%s.mgh',hemisphere(hem_id),annot_label_name),M,mr_parms);
    
    [vol, M, mr_parms, volsz] = load_mgh(sprintf('./data/matlab_data/MTLCorrelationInSurface_rev/%s.GroupNegativeCorrelation_%s.mgh',hemisphere(hem_id),annot_label_name));
    vol_sig = double(vol < 0.05);
    save_mgh(vol_sig,sprintf('./data/matlab_data/MTLCorrelationInSurface_rev/%s.GroupNegativeSignificance_%s.mgh',hemisphere(hem_id),annot_label_name),M,mr_parms);
end

disp('All finished...')