%% Testing joint representation difference in the first trial for subsequently remembered versus forgotten trials
% 3/16/2026 by Yuetong Bai
% In v2, analysis is conducted separately for each individual

% This analysis tests the relationship between subsequent memory effect and
% feature decoding in visual cortex for each visual feature; used for 

clear;

H1 = []; P1 = []; CI1 = []; stats1 = [];
H2 = []; P2 = []; CI2 = [];
H3 = []; P3 = []; CI3 = [];
means_1 = []; means_2 = []; means_3 = [];

for subj_id = 1:8

load(sprintf('data/matlab_data/extra_trials/ExtraTrialsAndTags_subj%02d.mat',subj_id));
load(sprintf('data/matlab_data/extra_vector/ExtraSumVectors_subj%02d_newtrials_rev.mat',subj_id));

% test 2nd remembered vs. 2nd forgotten trials - face
face_vector_secondrem = sum_vector_face(extra_first_2ndcorrect_tags==1);
face_vector_secondforg = sum_vector_face(extra_first_2ndcorrect_tags==0);

disp('Face Second remembered vs Second forgotten:')
disp(mean(face_vector_secondrem))
disp(mean(face_vector_secondforg))
[H,P,CI,stats] = ttest2(face_vector_secondrem,face_vector_secondforg)

H1(subj_id) = H;
P1(subj_id) = P;
CI1{subj_id} = CI;
stats1{subj_id} = stats;
means_1(subj_id,:) = [mean(face_vector_secondrem) mean(face_vector_secondforg)];

% test 2nd remembered vs. 2nd forgotten trials - person
person_vector_secondrem = sum_vector_person(extra_first_2ndcorrect_tags==1);
person_vector_secondforg = sum_vector_person(extra_first_2ndcorrect_tags==0);

disp('Person Second remembered vs Second forgotten:')
disp(mean(person_vector_secondrem))
disp(mean(person_vector_secondforg))
[H,P,CI,stats] = ttest2(person_vector_secondrem,person_vector_secondforg)

H2(subj_id) = H;
P2(subj_id) = P;
CI2{subj_id} = CI;
stats2{subj_id} = stats;
means_2(subj_id,:) = [mean(person_vector_secondrem) mean(person_vector_secondforg)];

% test 2nd remembered vs. 2nd forgotten trials - place
place_vector_secondrem = sum_vector_place(extra_first_2ndcorrect_tags==1);
place_vector_secondforg = sum_vector_place(extra_first_2ndcorrect_tags==0);

disp('Place Second remembered vs Second forgotten:')
disp(mean(place_vector_secondrem))
disp(mean(place_vector_secondforg))
[H,P,CI,stats] = ttest2(place_vector_secondrem,place_vector_secondforg)

H3(subj_id) = H;
P3(subj_id) = P;
CI3{subj_id} = CI;
stats3{subj_id} = stats;
means_3(subj_id,:) = [mean(place_vector_secondrem) mean(place_vector_secondforg)];

% test 2nd remembered vs. 2nd forgotten trials - sum of sum
sum_of_sum_vector_secondrem = sum_of_sum_vector(extra_first_2ndcorrect_tags==1);
sum_of_sum_vector_secondforg = sum_of_sum_vector(extra_first_2ndcorrect_tags==0);

disp('Sum of sum Second remembered vs Second forgotten:')
disp(mean(sum_of_sum_vector_secondrem))
disp(mean(sum_of_sum_vector_secondforg))
[H,P,CI,stats] = ttest2(sum_of_sum_vector_secondrem,sum_of_sum_vector_secondforg)

H4(subj_id) = H;
P4(subj_id) = P;
CI4{subj_id} = CI;
stats4{subj_id} = stats;
means_4(subj_id,:) = [mean(sum_of_sum_vector_secondrem) mean(sum_of_sum_vector_secondforg)];
% 
% % test 3rd remembered vs. 3rd forgotten trials
% sync_vector_thirdrem = sync_vector_2(extra_first_3rdcorrect_tags==1);
% sync_vector_thirdforg = sync_vector_2(extra_first_3rdcorrect_tags==0);
% 
% disp('Third remembered vs Third forgotten:')
% disp(mean(sync_vector_thirdrem))
% disp(mean(sync_vector_thirdforg))
% [H,P,CI] = ttest2(sync_vector_thirdrem,sync_vector_thirdforg)
% 
% H2(subj_id) = H;
% P2(subj_id) = P;
% CI2{subj_id} = CI;
% means_2(subj_id,:) = [mean(sync_vector_thirdrem) mean(sync_vector_thirdforg)];
% 
% % test 1st correct vs. 1st wrong trials
% sync_vector_firstcorrect = sync_vector_2(extra_first_correctreject_tags==1);
% sync_vector_firstwrong = sync_vector_2(extra_first_correctreject_tags==0);
% 
% disp('First correct vs First wrong:')
% disp(mean(sync_vector_firstcorrect))
% disp(mean(sync_vector_firstwrong))
% [H,P,CI] = ttest2(sync_vector_firstcorrect,sync_vector_firstwrong)
% 
% 
% H3(subj_id) = H;
% P3(subj_id) = P;
% CI3{subj_id} = CI;
% means_3(subj_id,:) = [mean(sync_vector_firstcorrect) mean(sync_vector_firstwrong)];

end

[H_group_1,P_group_1,CI_group_1,stats_group_1] = ttest(means_1(:,1),means_1(:,2));
[H_group_2,P_group_2,CI_group_2,stats_group_2] = ttest(means_2(:,1),means_2(:,2));
[H_group_3,P_group_3,CI_group_3,stats_group_3] = ttest(means_3(:,1),means_3(:,2));
[H_group_4,P_group_4,CI_group_4,stats_group_4] = ttest(means_4(:,1),means_4(:,2));

mean_group_1 = mean(means_1,1);
mean_group_2 = mean(means_2,1);
mean_group_3 = mean(means_3,1);
mean_group_4 = mean(means_4,1);