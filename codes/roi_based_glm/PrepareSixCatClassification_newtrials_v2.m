%% Prepare for six category classification: combination of indoor/outdoor, face/noface, person/noperson labels altogether
% 2/13/2024
% by Yuetong Bai
% In this script, we generate brain volume data that are separated into
% six conditions: combination of inidoor/outdoor(i), face/noface(f),
% person/noperson(p).
% This is then used for generating activation vectors and classification
% vectors for ROIs

% Implementation differences: Two things changed in extracting fMRI
% volumes: 
% 1. The label genearting process is different. As a result, we
% don't need to load in the data multiple times for each condition.
% instead, we only load once.
% 2. - in this version(v2) it is cancelled. We no longer z-score for each voxel within each session before the saving the
% volumes. Let's see if it is useful for extracting activation labels.

mvpa_add_paths;

for subj_id = 1:8

    disp(strcat('Subject ',num2str(subj_id)))
    disp('Loading trial numbers from v1...')

    resp = readtable(strcat('data/nsddata/ppdata/subj', num2str(subj_id,'%02d'),'/behav/responses.tsv'),'FileType','text','Delimiter','\t');

    % Note that this table starts from index 0 and is sorted by nsdid; nsdid corresponds to x73KID
    nsd_stim_categorized_mlabeled = readtable('../NSD_preview/nsd_stim_categorized_mlabeled.csv','Delimiter',',');

    session_length = 750;
    max_session = size(resp,1) / session_length;

    session_interval = [1 max_session]; % which sessions were included in our study

    load(sprintf('data/matlab_data/sixway/SixWayClassification_subj%02d_newtrials.mat',subj_id));

    six_falsealarm_tags = [];

    for trial_num = 1:size(six_trials_selected,2)
        trial_id_2 = six_trials_selected(trial_num);
        % 1 - the image appeared twice in this session; 0 - the image is new in this session
        if (resp{trial_id_2,'ISCORRECT'} == 1) 
            six_falsealarm_tags(trial_num) = 0;
        else
            six_falsealarm_tags(trial_num) = 1;
        end

    end

    %% Extract volume data for selected face / noface trials

    six_vols_selected = [];
    six_runs_selected = [];

    disp('Extracting volumes...')

    tmp_loadedsession = -1; % The session that is currently loaded from nifti file
    tmp_loadedvolume = []; % The current nifti volume being loaded
    for tmp_trial_id = six_trials_selected
        tmp_session = ceil(tmp_trial_id/750);
        if mod(tmp_trial_id,750) == 0
            tmp_insessionid = 750;
        else
            tmp_insessionid = mod(tmp_trial_id,750);
        end

        if tmp_session ~= tmp_loadedsession
            clear('tmp_loadedvolume'); % To avoid memory issue, clear previous loaded file before loading the new one?
            disp(strcat('Loading session ',num2str(tmp_session)));
            tmp_loadedsession = tmp_session;
            tmp_niifilename = strcat( 'data/subj', num2str(subj_id,'%02d') , '_beta/betas_session', num2str(tmp_loadedsession,'%02d') , '.nii.gz');
            tmp_loadedvolume = niftiread(tmp_niifilename);
%             tmp_loadedvolume = single(tmp_loadedvolume);
%             tmp_loadedvolume = zscore(tmp_loadedvolume,0,4); % we z-score for each volume within each session
        end
 
        six_vols_selected(:,:,:,end+1) = tmp_loadedvolume(:,:,:,tmp_insessionid);
        six_runs_selected(end+1) = tmp_session;
    end

    six_vols_selected = six_vols_selected(:,:,:,2:end);

    disp('Saving files...')

    mkdir('./data/matlab_data/sixway');

    save(strcat('./data/matlab_data/sixway/SixWayClassification_subj',num2str(subj_id,'%02d'),'_newtrials_v2.mat'), 'six_labels_selected', 'six_trials_selected', 'six_vols_selected','six_runs_selected','six_falsealarm_tags','-v7.3');
end