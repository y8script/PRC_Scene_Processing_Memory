%% Validation test for ROIs - testing indoor/outdoor classification on place ROIs and other ROIs
% we are still using v1 mat file(not controlling for face/noface, and try
% classification on normalized vectors
% V2 now already normalize each volume, and is similar to Face V2pt5
% 10/21/23
% by Yuetong

% Note: on server, it needs to run on r2018a

addpath('/home/yub36/Volumes/Coutanche/Shared/Yuetong/addons/princeton-mvpa-toolbox');
addpath('/home/yub36/Volumes/Coutanche/Shared/Yuetong/addons/spm12');

mvpa_add_paths;

for subj_id = 1:8
    
    fprintf('subj %02d \n', subj_id);
    % if exist('all_place_vols_selected','var') == 0
    load(strcat('./data/matlab_data/placeval/PlaceROIValidationV2_subj',num2str(subj_id,'%02d'),'.mat'));
    % end
    
    
    
    [all_runs_selected,sortIdx] = sort(all_place_runs_selected);
    
    all_labels_selected = all_place_labels_selected(sortIdx);
    
    all_vols_selected = all_place_vols_selected(:,:,:,sortIdx);
    
    % roi_faces = niftiread('data/nsddata/ppdata/subj01/func1mm/roi/floc-faces.nii.gz');
    
    disp('Loading data complete!');
    
    %%
    
    
    subj = init_subj('place_validation',strcat('subj',num2str(subj_id,'%02d')));
    
    subj = init_object(subj,'regressors','conds');
    
    all_regressors = [all_labels_selected; 1 - all_labels_selected];
    
    subj = set_mat(subj,'regressors','conds',all_regressors);
    
    condnames = {'indoor','outdoor'}; % indoor as 1 in the first row
    
    subj = set_objfield(subj,'regressors','conds','condnames',condnames);
    
    subj = init_object(subj,'selector','runs');
    
    subj = set_mat(subj,'selector','runs',all_runs_selected);
    
    subj = create_xvalid_indices(subj,'runs');
    
    class_args.train_funct_name = 'train_bp';
    
    class_args.test_funct_name = 'test_bp';
    
    class_args.nHidden = 0;
    
    subj = scramble_regressors(subj,'conds','runs','scrambled_conds');
    
    %% Set up classification - ROI specific
    
    %     roi_list = ["floc-ofa" "floc-ffa-1" "floc-ffa-2" "floc-atl-faces" ...\
    %         "floc-ppa" "floc-opa" "floc-rsc" "floc-owfa" "floc-vwfa-1"  ...\
    %         "floc-vwfa-2" "floc-mtl-words" ...\
    %         "sulc-sfrs" "sulc-cs" "sulc-ifg" "sulc-prcs" "sulc-cgs" "sulc-ips" "sulc-sts" "sulc-ifrs" "sulc-os" ...\
    %         "mtl-erc" "mtl-ca1" "mtl-dg"];
    
    %     roi_list = ["floc-ofa-v2" "floc-ffa-1-v2" "floc-ffa-2-v2" ...\
    %         "floc-ppa-v2" "floc-opa-v2" "floc-rsc-v2" ...\
    %         "floc-eba-v2" "floc-fba-2-v2" ...\
    %         "sulc-sfrs" "sulc-cs" "sulc-ifg" "sulc-prcs" "sulc-cgs" "sulc-ips" "sulc-sts" "sulc-ifrs" "sulc-os" ...\
    %         "mtl-erc" "mtl-ca1" "mtl-dg" ...\
    %         "PRC" "hippo_all"];
    
    roi_list = ["floc-ofa-v2" "floc-ffa-1-v2" "floc-ffa-2-v2" ...\
        "floc-ppa-v2" "floc-opa-v2" "floc-rsc-v2" ...\
        "animatev2" ...\
        "floc-eba-v2" "floc-fba-1-v2" "floc-fba-2-v2" ...\
        "PRC" "hippo_all"];
    
    % roi_list = ["floc-ffa-1" "floc-ppa" "sulc-ips"];
    
    tmp_cnt = 0;
    
    results = {};
    
    for roi_name = roi_list
        char_name = char(roi_name);
        disp(char_name);
        
        %subj = load_spm_mask(subj,char_name,strcat('data/matlab_data/subj',num2str(subj_id,'%02d'),'/',char_name,'.nii'));
        
        % try
        %     subj = load_spm_mask(subj,char_name,strcat('data/matlab_data/subj',num2str(subj_id,'%02d'),'/',char_name,'.nii'));
        % catch
        %     continue
        % end
        
        try
            subj = load_spm_mask(subj,char_name,strcat('data/matlab_data/subj',num2str(subj_id,'%02d'),'/',char_name,'.nii'));
        catch
            try
                subj = load_afni_mask(subj,char_name,strcat('data/matlab_data/subj',num2str(subj_id,'%02d'),'/',char_name,'+orig.BRIK.gz'));
            catch
                continue
            end
        end
        
        subj = load_matrix_pattern(subj,strcat('place-',char_name),char_name,all_vols_selected);
        
        tmp_pattern = get_mat(subj,'pattern',strcat('place-',char_name));
        
        tmp_norm = normalize(tmp_pattern,2);
        
        subj = set_mat(subj,'pattern',strcat('place-',char_name),tmp_norm);
        
        % subj = zscore_runs(subj,strcat('face-',roi_name),'runs');
        
        tmp_cnt = tmp_cnt + 1;
        
        results{tmp_cnt,1} = roi_name;
        
        [subj tmp_result] = cross_validation(subj,strcat('place-',char_name),'conds','runs_xval',char_name,class_args);
        
        results{tmp_cnt,2} = tmp_result.total_perf;
        
        %     [subj tmp_result] = cross_validation(subj,strcat('place-',char_name),'scrambled_conds','runs_xval',char_name,class_args);
        %
        %     results{tmp_cnt,3} = tmp_result.total_perf;
        
    end
    
    save(strcat('data/matlab_data/placeval/PlaceROIValidationV2Results_subj',num2str(subj_id,'%02d'),'.mat'), 'results');
    
end