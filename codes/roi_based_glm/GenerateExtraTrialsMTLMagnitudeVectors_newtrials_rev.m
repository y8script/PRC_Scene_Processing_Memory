%% Generate activation magnitude vectors for hippocampus ROIS - for selected sixway new trials
% 2/27/2024 by Yuetong Bai
clear;

addpath('/home/yub36/Volumes/Coutanche/Shared/Yuetong/addons/princeton-mvpa-toolbox');
addpath('/home/yub36/Volumes/Coutanche/Shared/Yuetong/addons/spm12');

mvpa_add_paths;

mkdir('data/matlab_data/extra_vector');

for subj_id = 1:8

    fprintf('subj%02d\n',subj_id);

    load(sprintf('data/matlab_data/extra_trials/ExtraTrialsAndTags_subj%02d',subj_id));

    %% Extract ROI-specific patterns (but not doing any classifications)

    % roi_list = ["floc-ofa" "floc-ffa-1" "floc-ffa-2" "floc-atl-faces" ...\
    %     "floc-ppa" "floc-opa" "floc-rsc" "floc-owfa" "floc-vwfa-1"  ...\
    %     "floc-vwfa-2" "floc-mtl-words" ...\
    %     "sulc-sfrs" "sulc-cs" "sulc-ifg" "sulc-prcs" "sulc-cgs" "sulc-ips" "sulc-sts" "sulc-ifrs" "sulc-os" ...\
    %     "mtl-erc" "mtl-ca1" "mtl-dg" ...\
    %     "animatev1"];

    % roi_list = ["floc-ofa" "floc-ffa-1" "floc-ffa-2" "floc-atl-faces" ...\
    %     "floc-ppa" "floc-opa" "floc-rsc" ...\
    %     "animatev1"];

    % roi_list = ["floc-ofa-v2" "floc-ffa-1-v2" "floc-ffa-2-v2" ...\
    %     "floc-ppa-v2" "floc-opa-v2" "floc-rsc-v2" ...\
    %     "floc-eba-v2" "floc-fba-1-v2" "floc-fba-2-v2" ...\
    %     "atl_lh_v1" "atl_rh_v1" ...\
    %     "SUB" "CA1" "CA2" "CA3" "DG"];


    % roi_list_act = ["SUB" "CA1" "CA2" "CA3" "DG" ...\
    %     "hippo_lh" "hippo_rh" ...\
    %     "ERC" "PRC" "PHC" "HT" ...\
    %     "atl_lh_v1" "atl_rh_v1" "A1" "MBelt" "LBelt" "whitematter" "hippo_all"];

    roi_list_act = ["floc-ofa-v2" "floc-ffa-1-v2" "floc-ffa-2-v2" ...\
        "floc-eba-v2" "floc-fba-2-v2" ...\
        "floc-ppa-v2" "floc-opa-v2" "floc-rsc-v2" ...\
        "atl_lh_v1" "atl_rh_v1" ...\
        "SUB" "CA1" "CA2" "CA3" "DG" ...\
        "PRC" "PRC_lh" "PRC_rh" "hippo_all" "hippo_lh" "hippo_rh" ...\
        "whitematter"];


    %% start trial-by-trial classification. We use a leave-one-out approach, train the classifier using remaining trials and

    a_vectors_extra_new = [];

    tmp_loadedsession = -1; % The session that is currently loaded from nifti file
    tmp_loadedvolume = []; % The current nifti volume being loaded

    for tmp_trial_num = 1 : size(extra_trials_new,2)
        %disp(sprintf('trying trial %d for subj %02d',trial_id,subj_id));
        tmp_trial_id = extra_trials_new(tmp_trial_num);
        disp(tmp_trial_id)
        tmp_session = ceil(tmp_trial_id/750);
        if mod(tmp_trial_id,750) == 0
            tmp_insessionid = 750;
        else
            tmp_insessionid = mod(tmp_trial_id,750);
        end

        if tmp_session ~= tmp_loadedsession
            disp(strcat('Loading session ',num2str(tmp_session)));
            tmp_loadedsession = tmp_session;
            tmp_niifilename = strcat( 'data/subj', num2str(subj_id,'%02d') , '_beta/betas_session', num2str(tmp_loadedsession,'%02d') , '.nii.gz');
            tmp_loadedvolume = niftiread(tmp_niifilename);
            tmp_loadedvolume = single(tmp_loadedvolume);
            tmp_loadedvolume = zscore(tmp_loadedvolume,0,4); % we z-score for each volume within each session

            subj = init_subj('six_classification_session',strcat('subj',num2str(subj_id,'%02d')));

            roi_vectors_act = {};
            tmp_cnt = 0;

            for roi_name = roi_list_act

                char_name = char(roi_name);
                disp(char_name);
                try
                    subj = load_spm_mask(subj,char_name,strcat('data/matlab_data/subj',num2str(subj_id,'%02d'),'/',char_name,'.nii'));
                catch
                    try
                        subj = load_afni_mask(subj,char_name,strcat('data/matlab_data/subj',num2str(subj_id,'%02d'),'/',char_name,'+orig.BRIK.gz'));
                    catch
                        continue
                    end
                end
                subj = load_matrix_pattern(subj,sprintf('six-%s',char_name),char_name,tmp_loadedvolume);

                % subj = zscore_runs(subj,strcat('face-',roi_name),'runs');

                tmp_cnt = tmp_cnt + 1;

                roi_vectors_act{tmp_cnt,1} = roi_name;
            end
        end % end creating new subj

            for roi_id = 1 : size(roi_vectors_act,1)
                %disp(sprintf('trying %s for subj %02d',roi_vectors{roi_id},subj_id));
                original_ptn = get_mat(subj,'pattern',sprintf('six-%s',roi_vectors_act{roi_id}));
                target_ptn = original_ptn(:,tmp_insessionid );
                a_vectors_extra_new(roi_id,tmp_trial_num) = mean(target_ptn); % whether the classification is correct
            end

        end

        save(sprintf('data/matlab_data/extra_vector/ExtraActivationVectors_subj%02d_newtrials_rev.mat',subj_id), "roi_vectors_act", "a_vectors_extra_new");
    end