%% Generate activation magnitude vectors for hippocampus ROIS - for selected sixway new trials
% 2/13/2024 by Yuetong Bai

addpath('/home/yub36/Volumes/Coutanche/Shared/Yuetong/addons/princeton-mvpa-toolbox');
addpath('/home/yub36/Volumes/Coutanche/Shared/Yuetong/addons/spm12');

mkdir('data/matlab_data/actvector');

mvpa_add_paths;

for subj_id = 1:8

fprintf('subj%02d\n',subj_id);

% if exist('all_vols_selected','var') == 0
    load(strcat('./data/matlab_data/sixway/SixWayClassification_subj',num2str(subj_id,'%02d'),'_newtrials_v2.mat'));
% end



[six_runs_selected,sortIdx] = sort(six_runs_selected);

six_labels_selected = six_labels_selected(sortIdx);

six_vols_selected = six_vols_selected(:,:,:,sortIdx);

% roi_faces = niftiread('data/nsddata/ppdata/subj01/func1mm/roi/floc-faces.nii.gz');

disp('Loading data complete!');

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

roi_vectors = {};

% roi_list = ["floc-ofa-v2" "floc-ffa-1-v2" "floc-ffa-2-v2" ...\
%     "floc-ppa-v2" "floc-opa-v2" "floc-rsc-v2" ...\
%     "floc-eba-v2" "floc-fba-1-v2" "floc-fba-2-v2" ...\
%     "atl_lh_v1" "atl_rh_v1" ...\
%     "SUB" "CA1" "CA2" "CA3" "DG"];

subj = init_subj('sixway_get_activation',strcat('subj',num2str(subj_id,'%02d')));

roi_list = ["SUB" "CA1" "CA2" "CA3" "DG" ...\
    "hippo_lh" "hippo_rh" ...\
    "ERC" "PRC" "PHC" "HT" "hippo_all"];  

tmp_cnt = 0;

for roi_name = roi_list
    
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
    subj = load_matrix_pattern(subj,sprintf('six-%s',char_name),char_name,six_vols_selected);

    % subj = zscore_runs(subj,strcat('face-',roi_name),'runs');
    
    tmp_cnt = tmp_cnt + 1;

    roi_vectors{tmp_cnt,1} = roi_name;
end

%% extract activation vectors

a_vectors = [];

for trial_id = 1 : size(six_trials_selected,2)
    disp(sprintf('trying trial %d for subj %02d',trial_id,subj_id));
    
    for roi_id = 1 : size(roi_vectors,1)
        %disp(sprintf('trying %s for subj %02d',roi_vectors{roi_id},subj_id));
        original_ptn = get_mat(subj,'pattern',sprintf('six-%s',roi_vectors{roi_id}));
        target_ptn = original_ptn(:,trial_id);
        a_vectors(roi_id,trial_id) = mean(target_ptn); % whether the classification is correct
    end

end


%% For new trials, see if the image is correctly recognized for the second and third trials

resp = readtable(strcat('data/nsddata/ppdata/subj', num2str(subj_id,'%02d'),'/behav/responses.tsv'),'FileType','text','Delimiter','\t');

six_2ndcorrect_tags = [];
six_3rdcorrect_tags = [];

for trial_num = 1:size(six_trials_selected,2)
    %img_id = resp{six_trials_selected(trial_num),"x73KID"};
    img_id = resp{six_trials_selected(trial_num),5};

    tmp_three_trials = find(resp{:,'x73KID'} == img_id);

    if size(tmp_three_trials,1) == 3
        six_2ndcorrect_tags(trial_num) = resp{tmp_three_trials(2),'ISCORRECT'};
        six_3rdcorrect_tags(trial_num) = resp{tmp_three_trials(3),'ISCORRECT'};
    else if size(tmp_three_trials,1) == 2
            six_2ndcorrect_tags(trial_num) = resp{tmp_three_trials(2),'ISCORRECT'};
            six_3rdcorrect_tags(trial_num) = NaN;
    else
        six_2ndcorrect_tags(trial_num) = NaN;
        six_3rdcorrect_tags(trial_num) = NaN;
    end
    end

end

save(sprintf('data/matlab_data/actvector/ActivationVectors_subj%02d_newtrials_v2.mat',subj_id), "roi_vectors", "a_vectors","six_falsealarm_tags","six_2ndcorrect_tags","six_3rdcorrect_tags");
end