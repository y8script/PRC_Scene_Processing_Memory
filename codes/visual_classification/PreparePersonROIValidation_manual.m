%% Explore how to load data, and prepare for sanity check - classifying manipulablility for face ROIs - low memory version
% 1/23/2024
% by Yuetong Bai
% We select random images with or without person, controlling for
% indoor/outdoor in preparation for ROI validation
% come from preparefacevalidation v2, using manual labels for person
% Note: new in this step, the number of trials selected for classification
% becomes variable. It becomes the number of all available word indoor
% trilas or word outdoor trials, because of the limited number of trials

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

    disp(strcat('Subject ',num2str(subj_id)))
    disp('Generating trial numbers...')

    resp = readtable(strcat('data/nsddata/ppdata/subj', num2str(subj_id,'%02d'),'/behav/responses.tsv'),'FileType','text','Delimiter','\t');

    % Note that this table starts from index 0 and is sorted by nsdid; nsdid corresponds to x73KID
    nsd_stim_categorized_mlabeled = readtable('../NSD_preview/nsd_stim_categorized_mlabeled.csv','Delimiter',',');

    session_length = 750;
    max_session = size(resp,1) / session_length;

    person_indoor_trials = [];
    person_outdoor_trials = [];
    noperson_indoor_trials = [];
    noperson_outdoor_trials = [];

    session_interval = [1 max_session]; % which sessions were included in our study

    for trial_id = (session_interval(1) - 1) * session_length + 1 : session_interval(2) * session_length
        if resp{trial_id,'ISOLD'} == 0 % we are only selecting images seen for the first time
            nsdId = resp{trial_id,'x73KID'};
            % note : in nsd_stim_categorized files, nsdId is 0-based; in resp, nsdId is 1-based; however, we don't need to do anything about this because both of the table starts at 1.
            if (nsd_stim_categorized_mlabeled{nsdId,'manual_label_person'} == 1) && (nsd_stim_categorized_mlabeled{nsdId,'exclusion_place'} == 0)% coarse classification of face/noface, with face_merged-1 and person-0 classified as face-coarse-0
                if (nsd_stim_categorized_mlabeled{nsdId,'indoor_cnn'} == 1) 
                    person_indoor_trials = [person_indoor_trials trial_id];
                else if (nsd_stim_categorized_mlabeled{nsdId,'indoor_cnn'} == 0)
                        person_outdoor_trials = [person_outdoor_trials trial_id];
                end
                end
            else if (nsd_stim_categorized_mlabeled{nsdId,'manual_label_person'} == 0) && (nsd_stim_categorized_mlabeled{nsdId,'exclusion_place'} == 0)
                    if (nsd_stim_categorized_mlabeled{nsdId,'indoor_cnn'} == 1)
                        noperson_indoor_trials = [noperson_indoor_trials trial_id];
                    else if (nsd_stim_categorized_mlabeled{nsdId,'indoor_cnn'} == 0)
                            noperson_outdoor_trials = [noperson_outdoor_trials trial_id];
                    end
                    end
            end
            end
        end
    end

    trainval_size = min([500,size(person_indoor_trials,2),size(person_outdoor_trials,2),size(noperson_indoor_trials,2),size(noperson_outdoor_trials,2)]) * 2; % number of cases for each label

    person_indoor_trials_selected = person_indoor_trials(randperm(size(person_indoor_trials,2),trainval_size/2));
    person_outdoor_trials_selected = person_outdoor_trials(randperm(size(person_outdoor_trials,2),trainval_size/2));
    noperson_indoor_trials_selected = noperson_indoor_trials(randperm(size(noperson_indoor_trials,2),trainval_size/2));
    noperson_outdoor_trials_selected = noperson_outdoor_trials(randperm(size(noperson_outdoor_trials,2),trainval_size/2));

    person_trials_selected = [person_indoor_trials_selected person_outdoor_trials_selected];
    noperson_trials_selected = [noperson_indoor_trials_selected noperson_outdoor_trials_selected];

    person_trials_selected = sort(person_trials_selected);
    noperson_trials_selected = sort(noperson_trials_selected);

    %% Extract volume data for selected face / noface trials

    all_person_vols_selected = [];
    all_person_runs_selected = [];
    disp('Extracting person volumes...')

    tmp_loadedsession = -1; % The session that is currently loaded from nifti file
    tmp_loadedvolume = []; % The current nifti volume being loaded
    for tmp_trial_id = person_trials_selected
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

        all_person_vols_selected(:,:,:,end+1) = tmp_loadedvolume(:,:,:,tmp_insessionid);
        all_person_runs_selected(end+1) = tmp_session;
    end

    disp('Extracting noperson volumes...')

    tmp_loadedsession = -1; % The session that is currently loaded from nifti file
    tmp_loadedvolume = []; % The current nifti volume being loaded
    for tmp_trial_id = noperson_trials_selected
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

        all_person_vols_selected(:,:,:,end+1) = tmp_loadedvolume(:,:,:,tmp_insessionid);
        all_person_runs_selected(end+1) = tmp_session;
    end

    all_person_vols_selected = all_person_vols_selected(:,:,:,2:end);

    all_person_trials_selected = [person_trials_selected noperson_trials_selected];

    all_person_labels_selected = [ones(1,trainval_size) zeros(1,trainval_size)];

    disp('Saving files...')

    mkdir('./data/matlab_data/personval');

    save(strcat('./data/matlab_data/personval/PersonROIValidation_subj',num2str(subj_id,'%02d'),'_manual.mat'), 'all_person_labels_selected', 'all_person_trials_selected', 'all_person_vols_selected','all_person_runs_selected','-v7.3');
end