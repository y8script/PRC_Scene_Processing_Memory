%% Explore how to load data, and prepare for sanity check - classifying face with face ROIs - low memory version
% 10/23/2023
% by Yuetong
% In this version, we control the number of indoor/outdoor trials for
% face/noface trials, to try to get a reasonable validation result
% Parrallel to step1 v2



% session_interval = 1:5;
%
% for session_id = session_interval
%     session_name = strcat( 'subj' , num2str(subj_id,'%02d') , "_session" , num2str(session_id,'%02d') );
%     disp(session_name)
%
%     if isempty(Vols{session_id})
%         tmp_niifilename = strcat( 'data/subj', num2str(subj_id,'%02d') , '_beta/betas_session', num2str(session_id,'%02d') , '.nii.gz');
%         Vols{session_id} = niftiread(tmp_niifilename);
%     end
% end

%roi_faces = niftiread('data/nsddata/ppdata/subj01/func1mm/roi/floc-faces.nii.gz');

for subj_id = 1:8

    disp('Generating trial numbers...')

    resp = readtable(strcat('data/nsddata/ppdata/subj', num2str(subj_id,'%02d'),'/behav/responses.tsv'),'FileType','text','Delimiter','\t');

    % Note that this table starts from index 0 and is sorted by nsdid; nsdid corresponds to x73KID
    nsd_stim_categorized_coarse = readtable('../NSD_preview/nsd_stim_categorized_coarse.csv','Delimiter',',');

    session_length = 750;

    face_indoor_trials = [];
    face_outdoor_trials = [];
    noface_indoor_trials = [];
    noface_outdoor_trials = [];


    session_interval = [1 30]; % which sessions were included in our study

    for trial_id = (session_interval(1) - 1) * session_length + 1 : session_interval(2) * session_length
        if resp{trial_id,'ISOLD'} == 0 % we are only selecting images seen for the first time
            nsdId = resp{trial_id,'x73KID'};
            if (nsd_stim_categorized_coarse{nsdId,'face_coarse'} == 1) % coarse classification of face/noface, with face_merged-1 and person-0 classified as face-coarse-0
                if (nsd_stim_categorized_coarse{nsdId,'indoor_cnn'} == 1) && (nsd_stim_categorized_coarse{nsdId,'exclusion_place'} == 0)
                    face_indoor_trials = [face_indoor_trials trial_id];
                else if (nsd_stim_categorized_coarse{nsdId,'indoor_cnn'} == 0) && (nsd_stim_categorized_coarse{nsdId,'exclusion_place'} == 0)
                        face_outdoor_trials = [face_outdoor_trials trial_id];
                end
                end
            else
                if (nsd_stim_categorized_coarse{nsdId,'indoor_cnn'} == 1) && (nsd_stim_categorized_coarse{nsdId,'exclusion_place'} == 0)
                    noface_indoor_trials = [noface_indoor_trials trial_id];
                else if (nsd_stim_categorized_coarse{nsdId,'indoor_cnn'} == 0) && (nsd_stim_categorized_coarse{nsdId,'exclusion_place'} == 0)
                        noface_outdoor_trials = [noface_outdoor_trials trial_id];
                end
                end
            end
        end
    end

    trainval_size = 1300; % number of cases for each label

    face_indoor_trials_selected = face_indoor_trials(randperm(size(face_indoor_trials,2),trainval_size/2));
    face_outdoor_trials_selected = face_outdoor_trials(randperm(size(face_outdoor_trials,2),trainval_size/2));
    noface_indoor_trials_selected = noface_indoor_trials(randperm(size(noface_indoor_trials,2),trainval_size/2));
    noface_outdoor_trials_selected = noface_outdoor_trials(randperm(size(noface_outdoor_trials,2),trainval_size/2));

    % we also added trials here for controlled indoor and outdoor
    % classifications

    indoor_trials_selected = [face_indoor_trials_selected noface_indoor_trials_selected];
    outdoor_trials_selected = [face_outdoor_trials_selected noface_outdoor_trials_selected];

    indoor_trials_selected = sort(indoor_trials_selected);
    outdoor_trials_selected = sort(outdoor_trials_selected);

    %% Extract volume data for selected indoor / outdoor trials

    all_place_vols_selected = [];
    all_place_runs_selected = [];
    disp('Extracting indoor volumes...')

    tmp_loadedsession = -1; % The session that is currently loaded from nifti file
    tmp_loadedvolume = []; % The current nifti volume being loaded
    for tmp_trial_id = indoor_trials_selected
        tmp_session = ceil(tmp_trial_id/750);
        if mod(tmp_trial_id,750) == 0
            tmp_insessionid = 750;
        else
            tmp_insessionid = mod(tmp_trial_id,750);
        end

        if tmp_session ~= tmp_loadedsession
            clear('tmp_loadedvolume'); % To save memory, clear previous loaded file
            disp(strcat('Loading session ',num2str(tmp_session)));
            tmp_loadedsession = tmp_session;
            tmp_niifilename = strcat( 'data/subj', num2str(subj_id,'%02d') , '_beta/betas_session', num2str(tmp_loadedsession,'%02d') , '.nii.gz');
            tmp_loadedvolume = niftiread(tmp_niifilename);
        end

        all_place_vols_selected(:,:,:,end+1) = tmp_loadedvolume(:,:,:,tmp_insessionid);
        all_place_runs_selected(end+1) = tmp_session;
    end

    disp('Extracting outdoor volumes...')

    tmp_loadedsession = -1; % The session that is currently loaded from nifti file
    tmp_loadedvolume = []; % The current nifti volume being loaded
    for tmp_trial_id = outdoor_trials_selected
        tmp_session = ceil(tmp_trial_id/750);
        if mod(tmp_trial_id,750) == 0
            tmp_insessionid = 750;
        else
            tmp_insessionid = mod(tmp_trial_id,750);
        end

        if tmp_session ~= tmp_loadedsession
            clear('tmp_loadedvolume'); % To save memory, clear previous loaded file
            disp(strcat('Loading session ',num2str(tmp_session)));
            tmp_loadedsession = tmp_session;
            tmp_niifilename = strcat( 'data/subj', num2str(subj_id,'%02d') , '_beta/betas_session', num2str(tmp_loadedsession,'%02d') , '.nii.gz');
            tmp_loadedvolume = niftiread(tmp_niifilename);
        end

        all_place_vols_selected(:,:,:,end+1) = tmp_loadedvolume(:,:,:,tmp_insessionid);
        all_place_runs_selected(end+1) = tmp_session;
    end

    all_place_vols_selected = all_place_vols_selected(:,:,:,2:end);

    all_place_trials_selected = [indoor_trials_selected outdoor_trials_selected];

    all_place_labels_selected = [ones(1,trainval_size) zeros(1,trainval_size)];

    disp('Saving files...')

    mkdir('./data/matlab_data/placeval');

    save(strcat('./data/matlab_data/placeval/PlaceROIValidationV2_subj',num2str(subj_id,'%02d'),'.mat'), 'all_place_labels_selected', 'all_place_trials_selected', 'all_place_vols_selected','all_place_runs_selected','-v7.3');

end