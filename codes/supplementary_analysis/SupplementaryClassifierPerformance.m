%% For supplementary information writing, calculate the group-level average classifier accuracy for each visual ROI on every classification task (face, body and place)
% 7/22/25 by Yuetong

% target_roi_list = {"floc-ofa-v2","floc-ffa-1-v2","floc-ffa-2-v2","floc-eba-v2","floc-fba-2-v2","floc-ppa-v2","floc-opa-v2","floc-rsc-v2", "PRC","hippo_all"};

target_roi_list = {"PRC","hippo_all"};

% 1st dimension: participant; 2nd dimension: roi
face_accuracies = [];
body_accuracies = [];
place_accuracies = [];

for subj_id = 1:8
    load(sprintf('data/matlab_data/placeval/PlaceROIValidationV2Results_subj%02d.mat',subj_id));
    for roi_id = 1:size(target_roi_list,2)
        place_accuracies(subj_id,roi_id) = results{find(strcmp([results{:,1}],target_roi_list{roi_id})),2};
    end
    
    load(sprintf('data/matlab_data/faceval/FaceROIValidationResults_subj%02d_manualv2.mat',subj_id));
    for roi_id = 1:size(target_roi_list,2)
        face_accuracies(subj_id,roi_id) = results{find(strcmp([results{:,1}],target_roi_list{roi_id})),2};
    end
    
    load(sprintf('data/matlab_data/personval/PersonROIValidationResults_subj%02d_manual.mat',subj_id));
    for roi_id = 1:size(target_roi_list,2)
        body_accuracies(subj_id,roi_id) = results{find(strcmp([results{:,1}],target_roi_list{roi_id})),2};
    end
    
end

    avg_face_acc = mean(face_accuracies,1);
    avg_body_acc = mean(body_accuracies,1);
    avg_place_acc = mean(place_accuracies,1);