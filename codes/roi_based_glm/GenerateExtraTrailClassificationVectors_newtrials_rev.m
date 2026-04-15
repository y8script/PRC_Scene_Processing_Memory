%% Generate the trial number for extra first/ second / third seen trials that are not included in the training of the classifiers -
% we only calculate the trial numbers and tags (correct or not; easy or
% hard) here, and the actual classification is followed in the next script
% 2/23/2024 by Yuetong Bai

% Labels:
%     i1_f1_p1 - 1
%     i0_f1_p1 - 2
%     i1_f0_p1 - 3
%     i0_f0_p1 - 4
%     i1_f0_p0 - 5
%     i0_f0_p0 - 6

clear;
mvpa_add_paths;

indoor_labels = [1 3 5];
outdoor_labels = [2 4 6];

face_labels = [1 2];
noface_labels = [3 4 5 6]; % no face trials are two times of face trials

person_labels = [1 2 3 4]; % person trials are two times of noperson trials
noperson_labels = [5 6];

for subj_id = 1:8

    fprintf('subj %02d\n',subj_id)
    disp('Loading data...')

    % Load selected trials
    load(strcat('./data/matlab_data/sixway/SixWayClassification_subj',num2str(subj_id,'%02d'),'_newtrials.mat'));

    %% Building classification model families
    mdls_place = {};
    mdls_person = {};
    mdls_face = {};

    % note that we don't sort trials based on run numbers here because we are not using mvpa toolbox
    place_labels_selected = double(ismember(six_labels_selected,indoor_labels));
    person_labels_selected = double(ismember(six_labels_selected,person_labels));
    face_labels_selected = double(ismember(six_labels_selected,face_labels));

    % Extract ROI-specific patterns (but not doing any classifications)
    roi_vectors_place = {};
    roi_vectors_face = {};
    roi_vectors_person = {};

    % roi_list_place = ["floc-ppa-v2" "floc-opa-v2" "floc-rsc-v2" ...\
    %     "atl_lh_v1" "atl_rh_v1" ...\
    %     "SUB" "CA1" "CA2" "CA3" "DG" "PRC" "PRC_lh" "PRC_rh" "hippo_lh" "hippo_rh"];
    % roi_list_person = ["floc-eba-v2" "floc-fba-1-v2" "floc-fba-2-v2" ...\
    %     "atl_lh_v1" "atl_rh_v1" ...\
    %     "SUB" "CA1" "CA2" "CA3" "DG" "PRC" "PRC_lh" "PRC_rh" "hippo_lh" "hippo_rh"];
    % roi_list_face = ["floc-ofa-v2" "floc-ffa-1-v2" "floc-ffa-2-v2" ...\
    %     "atl_lh_v1" "atl_rh_v1" ...\
    %     "SUB" "CA1" "CA2" "CA3" "DG" "PRC" "PRC_lh" "PRC_rh" "hippo_lh" "hippo_rh"];

    roi_list_face = ["floc-ofa-v2" "floc-ffa-1-v2" "floc-ffa-2-v2" ...\
        "floc-eba-v2" "floc-fba-2-v2" ...\
        "floc-ppa-v2" "floc-opa-v2" "floc-rsc-v2" ...\
        "atl_lh_v1" "atl_rh_v1" ...\
        "SUB" "CA1" "CA2" "CA3" "DG" ...\
        "PRC" "PRC_lh" "PRC_rh" "hippo_all" "hippo_lh" "hippo_rh"];

    roi_list_person = ["floc-ofa-v2" "floc-ffa-1-v2" "floc-ffa-2-v2" ...\
        "floc-eba-v2" "floc-fba-2-v2" ...\
        "floc-ppa-v2" "floc-opa-v2" "floc-rsc-v2" ...\
        "atl_lh_v1" "atl_rh_v1" ...\
        "SUB" "CA1" "CA2" "CA3" "DG" ...\
        "PRC" "PRC_lh" "PRC_rh" "hippo_all" "hippo_lh" "hippo_rh"];

    roi_list_place = ["floc-ofa-v2" "floc-ffa-1-v2" "floc-ffa-2-v2" ...\
        "floc-eba-v2" "floc-fba-2-v2" ...\
        "floc-ppa-v2" "floc-opa-v2" "floc-rsc-v2" ...\
        "atl_lh_v1" "atl_rh_v1" ...\
        "SUB" "CA1" "CA2" "CA3" "DG" ...\
        "PRC" "PRC_lh" "PRC_rh" "hippo_all" "hippo_lh" "hippo_rh"];

    disp('Building place models...')

    % Set up a temporary mvpa toolbox structure
    subj = init_subj('six_place_classification',strcat('subj',num2str(subj_id,'%02d')));

    tmp_cnt = 0;

    for roi_name = roi_list_place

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
        subj = load_matrix_pattern(subj,sprintf('six-classification-%s',char_name),char_name,six_vols_selected);

        % subj = zscore_runs(subj,strcat('face-',roi_name),'runs');

        tmp_cnt = tmp_cnt + 1;

        roi_vectors_place{tmp_cnt,1} = roi_name;
    end

    for roi_id = 1 : size(roi_vectors_place,1)
        %disp(sprintf('trying %s for subj %02d',roi_vectors{roi_id},subj_id));
        whole_ptn = get_mat(subj,'pattern',sprintf('six-classification-%s',roi_vectors_place{roi_id}));
        mdls_place{roi_id} = fitcsvm(whole_ptn',place_labels_selected);
    end

    disp('Building face models...')

    % Set up a temporary mvpa toolbox structure
    subj = init_subj('six_face_classification',strcat('subj',num2str(subj_id,'%02d')));

    tmp_cnt = 0;

    for roi_name = roi_list_face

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
        subj = load_matrix_pattern(subj,sprintf('six-classification-%s',char_name),char_name,six_vols_selected);

        % subj = zscore_runs(subj,strcat('face-',roi_name),'runs');

        tmp_cnt = tmp_cnt + 1;

        roi_vectors_face{tmp_cnt,1} = roi_name;
    end


    face_trials = [];
    noface_trials = [];

    for tmp_trial_id = 1 : size(face_labels_selected,2)
        if face_labels_selected(tmp_trial_id) == 1
            face_trials(end+1) = tmp_trial_id; % face = 1 trials - less of them
        else
            noface_trials(end+1) = tmp_trial_id; % face = 0 trials - more of them
        end
    end

    rand_idx_select_nf = randperm(size(noface_trials,2),size(face_trials,2)); % select part(nearnly half) of the 'more' trials
    noface_trials_selected = sort(noface_trials(rand_idx_select_nf));
    face_trials_training = [face_trials,noface_trials_selected];
    face_labels_training = face_labels_selected(face_trials_training);

    for roi_id = 1 : size(roi_vectors_face,1)
        %disp(sprintf('trying %s for subj %02d',roi_vectors{roi_id},subj_id));
        whole_ptn = get_mat(subj,'pattern',sprintf('six-classification-%s',roi_vectors_face{roi_id}));
        selected_ptn = whole_ptn(:,face_trials_training);
        mdls_face{roi_id} = fitcsvm(selected_ptn',face_labels_training);
    end

    disp('Building person models...')

    % Set up a temporary mvpa toolbox structure
    subj = init_subj('six_person_classification',strcat('subj',num2str(subj_id,'%02d')));

    tmp_cnt = 0;

    for roi_name = roi_list_person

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
        subj = load_matrix_pattern(subj,sprintf('six-classification-%s',char_name),char_name,six_vols_selected);

        % subj = zscore_runs(subj,strcat('face-',roi_name),'runs');

        tmp_cnt = tmp_cnt + 1;

        roi_vectors_person{tmp_cnt,1} = roi_name;
    end

    person_trials = [];
    noperson_trials = [];

    for tmp_trial_id = 1 : size(person_labels_selected,2)
        if person_labels_selected(tmp_trial_id) == 1
            person_trials(end+1) = tmp_trial_id; % person = 1 trials - more of them
        else
            noperson_trials(end+1) = tmp_trial_id; % person = 0 trials - less of them
        end
    end

    rand_idx_select_psn = randperm(size(person_trials,2),size(noperson_trials,2)); % select part(nearnly half) of the 'more' trials
    person_trials_selected = sort(person_trials(rand_idx_select_psn));
    person_trials_training = [person_trials_selected,noperson_trials];
    person_labels_training = person_labels_selected(person_trials_training);


    for roi_id = 1 : size(roi_vectors_person,1)
        %disp(sprintf('trying %s for subj %02d',roi_vectors{roi_id},subj_id));
        whole_ptn = get_mat(subj,'pattern',sprintf('six-classification-%s',roi_vectors_person{roi_id}));
        selected_ptn = whole_ptn(:,person_trials_training);
        mdls_person{roi_id} = fitcsvm(selected_ptn',person_labels_training);
    end



    %% Building classification vectors on extra trials based on all the models
    clearvars('-except',"mdls_place","mdls_face","mdls_person","roi_vectors_place","roi_vectors_face","roi_vectors_person","subj_id", ...\
        "indoor_labels","outdoor_labels","face_labels","noface_labels","person_labels","noperson_labels");

    load(sprintf('data/matlab_data/extra_trials/ExtraTrialsAndTags_subj%02d',subj_id));

    tmp_loadedsession = -1; % The session that is currently loaded from nifti file
    tmp_loadedvolume = []; % The current nifti volume being loaded

    c_vectors_place = [];
    c_vectors_face = [];
    c_vectors_person = [];

    place_labels_extra = double(ismember(extra_labels_new,indoor_labels));
    person_labels_extra = double(ismember(extra_labels_new,person_labels));
    face_labels_extra = double(ismember(extra_labels_new,face_labels));

    for tmp_trial_num = 1:size(extra_trials_new,2) % an assumption here is that the trials are sorted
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

            roi_vectors_all = unique([roi_vectors_face{:}, roi_vectors_person{:}, roi_vectors_place{:}]);

            for roi_name = roi_vectors_all % load roi patterns of this session into mvpa toolbox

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
                subj = load_matrix_pattern(subj,sprintf('sixway-%s',char_name),char_name,tmp_loadedvolume);
            end
        end % end if tmp_session ~= tmp_loadedsession

        % place classification vectors
        for roi_id = 1:size(roi_vectors_place,1)
            session_ptn = get_mat(subj,'pattern',sprintf('sixway-%s',roi_vectors_place{roi_id}));
            target_ptn = session_ptn(:,tmp_insessionid);
            pd_label = predict(mdls_place{roi_id},target_ptn');
            c_vectors_place(roi_id,tmp_trial_num) = double(pd_label == place_labels_extra(tmp_trial_num));
        end

        % person classification vectors
        for roi_id = 1:size(roi_vectors_person,1)
            session_ptn = get_mat(subj,'pattern',sprintf('sixway-%s',roi_vectors_person{roi_id}));
            target_ptn = session_ptn(:,tmp_insessionid);
            pd_label = predict(mdls_person{roi_id},target_ptn');
            c_vectors_person(roi_id,tmp_trial_num) = double(pd_label == person_labels_extra(tmp_trial_num));
        end

        % face classification vectors
        for roi_id = 1:size(roi_vectors_face,1)
            session_ptn = get_mat(subj,'pattern',sprintf('sixway-%s',roi_vectors_face{roi_id}));
            target_ptn = session_ptn(:,tmp_insessionid);
            pd_label = predict(mdls_face{roi_id},target_ptn');
            c_vectors_face(roi_id,tmp_trial_num) = double(pd_label == face_labels_extra(tmp_trial_num));
        end

    end % end trials loop

    mkdir('data/matlab_data/extra_vector');
    save(sprintf('data/matlab_data/extra_vector/ExtraClassificationVectors_subj%02d_newtrials_rev.mat',subj_id),"c_vectors_place","c_vectors_person","c_vectors_face","roi_vectors_place","roi_vectors_person","roi_vectors_face");

end

disp("Finished!")