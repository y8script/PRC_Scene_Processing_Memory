%% Validation test for ROIs - testing person/noperson classification on ATL and hippocampus ROIs
% in v2.5, do normalization to each volume before classification to see if
% we can solve the suspiciously high accuracy problems
% modified 1/23/24 for manual body labels
% by Yuetong Bai

addpath('/home/yub36/Volumes/Coutanche/Shared/Yuetong/addons/princeton-mvpa-toolbox');
addpath('/home/yub36/Volumes/Coutanche/Shared/Yuetong/addons/spm12');

mvpa_add_paths;

for subj_id = 1:8

% if exist('all_vols_selected','var') == 0
    load(strcat('./data/matlab_data/personval/PersonROIValidation_subj',num2str(subj_id,'%02d'),'_manual.mat'));
% end

[all_person_runs_selected,sortIdx] = sort(all_person_runs_selected);

all_person_labels_selected = all_person_labels_selected(sortIdx);

all_person_vols_selected = all_person_vols_selected(:,:,:,sortIdx);

% roi_faces = niftiread('data/nsddata/ppdata/subj01/func1mm/roi/floc-faces.nii.gz');

disp('Loading data complete!');

%% Set up classification - general setup

subj = init_subj('person_validation',strcat('subj',num2str(subj_id,'%02d')));

subj = init_object(subj,'regressors','conds');

all_regressors = [all_person_labels_selected; 1 - all_person_labels_selected];

subj = set_mat(subj,'regressors','conds',all_regressors);

condnames = {'person','noperson'};

subj = set_objfield(subj,'regressors','conds','condnames',condnames);

subj = init_object(subj,'selector','runs'); 

subj = set_mat(subj,'selector','runs',all_person_runs_selected); 

subj = create_xvalid_indices(subj,'runs');

class_args.train_funct_name = 'train_bp';

class_args.test_funct_name = 'test_bp';

class_args.nHidden = 0;

subj = scramble_regressors(subj,'conds','runs','scrambled_conds');

all_trials_len = size(all_person_labels_selected,2);

chunk_size = floor(all_trials_len / 5);

runs_2 = [ones(1,chunk_size) 2*ones(1,chunk_size) 3*ones(1,chunk_size) 4*ones(1,chunk_size) 5*ones(1,all_trials_len - 4 * chunk_size)];

subj = init_object(subj,'selector','runs_2');

subj = set_mat(subj,'selector','runs_2',runs_2);

subj = create_xvalid_indices(subj,'runs_2');

%% Set up classification - try one ROI
% 
% roi_name = 'floc-ffa-1'
% 
% subj = load_spm_mask(subj,roi_name,strcat('data/matlab_data/subj',num2str(subj_id,'%02d'),'/',roi_name,'.nii'));
% 
% subj = load_matrix_pattern(subj,strcat('face-',roi_name),roi_name,all_vols_selected);
% 
% % subj = zscore_runs(subj,strcat('face-',roi_name),'runs');
% 
% [subj tmp_result] = cross_validation(subj,strcat('face-',roi_name),'conds','runs_xval',roi_name,class_args);
% 
% [subj tmp_result] = cross_validation(subj,strcat('face-',roi_name),'scrambled_conds','runs_xval',roi_name,class_args);

%% Set up classification - ROI specific


% roi_list = ["floc-ofa" "floc-ffa-1" "floc-ffa-2" "floc-atl-faces" ...\
%     "floc-ppa" "floc-opa" "floc-rsc" "floc-owfa" "floc-vwfa-1"  ...\
%     "floc-vwfa-2" "floc-mtl-words" ...\
%     "sulc-sfrs" "sulc-cs" "sulc-ifg" "sulc-prcs" "sulc-cgs" "sulc-ips" "sulc-sts" "sulc-ifrs" "sulc-os" ...\
%     "mtl-erc" "mtl-ca1" "mtl-dg" ...\
%     "animatev1"];

% roi_list = ["floc-ofa" "floc-ffa-1" "floc-ffa-2" "floc-atl-faces" ...\
%     "floc-ppa" "floc-opa" "floc-rsc" ...\
%     "animatev1"];

% roi_list = ["atl_lh_v1" "atl_rh_v1" "hippo_lh" "hippo_rh"];

% roi_list = ["floc-ofa-v2" "floc-ffa-1-v2" "floc-ffa-2-v2" "floc-eba-v2" "floc-fba-2-v2" "floc-ppa-v2" "floc-opa-v2" "floc-rsc-v2"];

roi_list = ["floc-ofa-v2" "floc-ffa-1-v2" "floc-ffa-2-v2" ...\
    "floc-ppa-v2" "floc-opa-v2" "floc-rsc-v2" ...\
    "animatev2" ...\
    "floc-eba-v2" "floc-fba-1-v2" "floc-fba-2-v2" ...\
    "PRC" "hippo_all"];

tmp_cnt = 0;

results = {};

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
    
    subj = load_matrix_pattern(subj,strcat('person-',char_name),char_name,all_person_vols_selected);

    tmp_pattern = get_mat(subj,'pattern',strcat('person-',char_name));

    tmp_norm = normalize(tmp_pattern,2);

    subj = set_mat(subj,'pattern',strcat('person-',char_name),tmp_norm);

    % subj = zscore_runs(subj,strcat('face-',roi_name),'runs');
    
    tmp_cnt = tmp_cnt + 1;

    results{tmp_cnt,1} = roi_name;

    [subj tmp_result] = cross_validation(subj,strcat('person-',char_name),'conds','runs_xval',char_name,class_args);
    
    results{tmp_cnt,2} = tmp_result.total_perf;

%     [subj tmp_result] = cross_validation(subj,strcat('face-',char_name),'scrambled_conds','runs_xval',char_name,class_args);
% 
%     results{tmp_cnt,3} = tmp_result.total_perf;

end

save(strcat('data/matlab_data/personval/PersonROIValidationResults_subj',num2str(subj_id,'%02d'),'_manual.mat'), 'results');
end