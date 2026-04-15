% This is adapted from STep 52 for revision

% Note on the label for four volumes:
% 1st - face classification
% 2nd - person classification
% 3rd - place classification
% 4th - 2nd correct (subsequent memory effect)

% 3/12/26 by Yuetong


clear;
hemisphere = ["lh","rh"];
n_voxels = [];
mkdir('./data/matlab_data/MTLCorrelationInSurface_rev');


for subj_id = 1:8

    for hem_id = 1:2

        [vol, M, mr_parms, volsz] = load_mgh(sprintf('./data/matlab_data/MTLActivationInSurface/%s.AllExtraTrials_subj%02d.mgh',hemisphere(hem_id),subj_id));
        fs_activations = squeeze(vol);

        fprintf("subj%02d %s Loaded",subj_id,hemisphere(hem_id));
        load(sprintf("./data/matlab_data/extra_vector/ExtraClassificationVectors_subj%02d_newtrials_rev.mat",subj_id));
        load(sprintf("./data/matlab_data/extra_trials/ExtraTrialsAndTags_subj%02d.mat",subj_id));

        face_sum_vector = sum(c_vectors_face(1:3,:));
        person_sum_vector = sum(c_vectors_person(4:5,:));
        place_sum_vector = sum(c_vectors_place(6:8,:));

        [corrs_1 p_1] = corr(fs_activations',face_sum_vector','rows','complete');
        [corrs_2 p_2] = corr(fs_activations',person_sum_vector','rows','complete');
        [corrs_3 p_3] = corr(fs_activations',place_sum_vector','rows','complete');
        [corrs_4 p_4] = corr(fs_activations',extra_first_2ndcorrect_tags','rows','complete');
        
        disp(sum(p_1<0.05));
        disp(sum(p_2<0.05));
        disp(sum(p_3<0.05));
        disp(sum(p_4<0.05));

        sig_1 = (p_1 < 0.05) .* double(0.5 + 0.25 * sign(corrs_1));
        sig_2 = (p_2 < 0.05) .* double(0.5 + 0.25 * sign(corrs_2));
        sig_3 = (p_3 < 0.05) .* double(0.5 + 0.25 * sign(corrs_3));
        sig_4 = (p_4 < 0.05) .* double(0.5 + 0.25 * sign(corrs_4));
        %output_volume = [];

        n_voxels = size(vol,1);

        disp("Start Saving...")

        out_corrs_volume(:,:,:,1) = reshape(corrs_1,[n_voxels,1,1]);
        out_corrs_volume(:,:,:,2) = reshape(corrs_2,[n_voxels,1,1]);
        out_corrs_volume(:,:,:,3) = reshape(corrs_3,[n_voxels,1,1]);
        out_corrs_volume(:,:,:,4) = reshape(corrs_4,[n_voxels,1,1]);

        save_mgh(out_corrs_volume,sprintf('./data/matlab_data/MTLCorrelationInSurface_rev/%s.Corrs_subj%02d.mgh',hemisphere(hem_id),subj_id),M,mr_parms);

        out_ps_volume(:,:,:,1) = reshape(p_1,[n_voxels,1,1]);
        out_ps_volume(:,:,:,2) = reshape(p_2,[n_voxels,1,1]);
        out_ps_volume(:,:,:,3) = reshape(p_3,[n_voxels,1,1]);
        out_ps_volume(:,:,:,4) = reshape(p_4,[n_voxels,1,1]);

        save_mgh(out_ps_volume,sprintf('./data/matlab_data/MTLCorrelationInSurface_rev/%s.Ps_subj%02d.mgh',hemisphere(hem_id),subj_id),M,mr_parms);

        out_sig_volume(:,:,:,1) = reshape(sig_1,[n_voxels,1,1]);
        out_sig_volume(:,:,:,2) = reshape(sig_2,[n_voxels,1,1]);
        out_sig_volume(:,:,:,3) = reshape(sig_3,[n_voxels,1,1]);
        out_sig_volume(:,:,:,4) = reshape(sig_4,[n_voxels,1,1]);

        save_mgh(out_sig_volume,sprintf('./data/matlab_data/MTLCorrelationInSurface_rev/%s.Sig05_subj%02d.mgh',hemisphere(hem_id),subj_id),M,mr_parms);

        disp("Saving Complete")

    end

end