%% For revision: examine the univariate and trial-level MVPA accuracy of PRC when different numbers of visula ROI has correct classification
% This is modified from correct only version to generate figures for
% supplementary information
% 2/17/2024 by Yuetong Bai

% best run on r2023a?

clear;

sem_func = @(x) std(x) / sqrt(length(x));

trial_condition = 'Revision_ExtraNew';
% mkdir(sprintf('imgs/%s',trial_condition));

trial_counts = [];

sum_vector_face_allsubs = [];
sum_vector_person_allsubs = [];
sum_vector_place_allsubs = [];
sum_of_sum_vector_allsubs = [];

c_vectors_face_allsubs = [];
c_vectors_person_allsubs = [];
c_vectors_place_allsubs = [];

a_vectors_allsubs = [];

subnum_allsubs = [];

RT_vector_allsubs = [];

first_2ndcorrect_allsubs = [];
first_correctrej_allsubs = [];
first_3rdcorrect_allsubs = [];

for subj_id = 1:8
    load(sprintf('data/matlab_data/extra_vector/ExtraClassificationVectors_subj%02d_newtrials_rev.mat',subj_id));
    load(sprintf('data/matlab_data/extra_vector/ExtraActivationVectors_subj%02d_newtrials_rev.mat',subj_id));
    load(sprintf('data/matlab_data/extra_trials/ExtraTrialsAndTags_subj%02d',subj_id));
    load(sprintf('data/matlab_data/extra_vector/ExtraSumVectors_subj%02d_newtrials_rev.mat',subj_id))

    % correct_trialnums = extra_trials_new(:,extra_first_correctreject_tags == 1);
    % c_vectors_face = c_vectors_face(:,extra_first_correctreject_tags == 1);
    % c_vectors_person = c_vectors_person(:,extra_first_correctreject_tags == 1);
    % c_vectors_place = c_vectors_place(:,extra_first_correctreject_tags == 1);
    % a_vectors_extra_new = a_vectors_extra_new(:,extra_first_correctreject_tags == 1);

    % sum_vector_face = sum(c_vectors_face(1:3,:));
    % sum_vector_person = sum(c_vectors_person(4:5,:));
    % sum_vector_place = sum(c_vectors_place(6:8,:));

    % [g_vectors_face,id_face] = findgroups(sum_vector_face);

    sum_vector_face_allsubs = [sum_vector_face_allsubs sum_vector_face];
    sum_vector_person_allsubs = [sum_vector_person_allsubs sum_vector_person];
    sum_vector_place_allsubs = [sum_vector_place_allsubs sum_vector_place];

    sum_of_sum_vector_allsubs = [sum_of_sum_vector_allsubs sum_of_sum_vector];

    c_vectors_face_allsubs = [c_vectors_face_allsubs c_vectors_face];
    c_vectors_person_allsubs = [c_vectors_person_allsubs c_vectors_person];
    c_vectors_place_allsubs = [c_vectors_place_allsubs c_vectors_place];

    a_vectors_allsubs = [a_vectors_allsubs a_vectors_extra_new];

    subnum_allsubs = [subnum_allsubs, subj_id * ones(1,size(sum_vector_face,2))];


correct_trialnums = extra_trials_new;
resp = readtable(strcat('data/nsddata/ppdata/subj', num2str(subj_id,'%02d'),'/behav/responses.tsv'),'FileType','text','Delimiter','\t');
RT_vector_tmp = table2array(resp(correct_trialnums,'RT')); 
RT_vector_tmp = RT_vector_tmp'; % note that it is transversed here
RT_vector_allsubs = [RT_vector_allsubs RT_vector_tmp];

first_2ndcorrect_allsubs = [first_2ndcorrect_allsubs extra_first_2ndcorrect_tags];
first_3rdcorrect_allsubs = [first_3rdcorrect_allsubs extra_first_3rdcorrect_tags];
first_correctrej_allsubs = [first_correctrej_allsubs extra_first_correctreject_tags];
end

% face feature analysis

[g_vectors_face,id_face] = findgroups(sum_vector_face_allsubs);

TrialCount_face(id_face+1) = splitapply(@numel,ones(size(g_vectors_face)),g_vectors_face);

for roi_id = 1:size(roi_vectors_act)
    tmp_means_face = splitapply(@mean,a_vectors_allsubs(roi_id,:),g_vectors_face);
    MeanActivations_face(roi_id,id_face+1) = tmp_means_face;
    StdErrActivations_face(roi_id,id_face+1) = splitapply(sem_func,a_vectors_allsubs(roi_id,:),g_vectors_face) ;
end

for roi_id = 1:size(roi_vectors_face)
    tmp_means_face = splitapply(@mean,c_vectors_face_allsubs(roi_id,:),g_vectors_face);
    MeanAccuracies_face(roi_id,id_face+1) = tmp_means_face;
    StdErrAccuracies_face(roi_id,id_face+1) = splitapply(sem_func,c_vectors_face_allsubs(roi_id,:),g_vectors_face) ;
end



% person feature analysis

[g_vectors_person,id_person] = findgroups(sum_vector_person_allsubs);

TrialCount_person(id_person+1) = splitapply(@numel,ones(size(g_vectors_person)),g_vectors_person);

for roi_id = 1:size(roi_vectors_act)
    tmp_means_person = splitapply(@mean,a_vectors_allsubs(roi_id,:),g_vectors_person);
    MeanActivations_person(roi_id,id_person+1) = tmp_means_person;
    StdErrActivations_person(roi_id,id_person+1) = splitapply(sem_func,a_vectors_allsubs(roi_id,:),g_vectors_person);
end

for roi_id = 1:size(roi_vectors_face)
    tmp_means_person = splitapply(@mean,c_vectors_person_allsubs(roi_id,:),g_vectors_person);
    MeanAccuracies_person(roi_id,id_person+1) = tmp_means_person;
    StdErrAccuracies_person(roi_id,id_person+1) = splitapply(sem_func,c_vectors_person_allsubs(roi_id,:),g_vectors_person) ;
end

% place feature analysis

[g_vectors_place,id_place] = findgroups(sum_vector_place_allsubs);

TrialCount_place(id_place+1) = splitapply(@numel,ones(size(g_vectors_place)),g_vectors_place);

for roi_id = 1:size(roi_vectors_act)
    tmp_means_place = splitapply(@mean,a_vectors_allsubs(roi_id,:),g_vectors_place);
    MeanActivations_place(roi_id,id_place+1) = tmp_means_place;
    StdErrActivations_place(roi_id,id_place+1) = splitapply(sem_func,a_vectors_allsubs(roi_id,:),g_vectors_place) ;
end

for roi_id = 1:size(roi_vectors_face)
    tmp_means_place = splitapply(@mean,c_vectors_place_allsubs(roi_id,:),g_vectors_place);
    MeanAccuracies_place(roi_id,id_place+1) = tmp_means_place;
    StdErrAccuracies_place(roi_id,id_place+1) = splitapply(sem_func,c_vectors_place_allsubs(roi_id,:),g_vectors_place) ;
end

% sum of sum analysis

[g_vectors_sum,id_sum] = findgroups(sum_of_sum_vector_allsubs);

TrialCount_sum(id_sum+1) = splitapply(@numel,ones(size(g_vectors_sum)),g_vectors_sum);

for roi_id = 1:size(roi_vectors_act)
    tmp_means_sum = splitapply(@mean,a_vectors_allsubs(roi_id,:),g_vectors_sum);
    MeanActivations_sum(roi_id,id_sum+1) = tmp_means_sum;
    StdErrActivations_sum(roi_id,id_sum+1) = splitapply(sem_func,a_vectors_allsubs(roi_id,:),g_vectors_sum) ;
end


% subsequent memory analysis


Mean2ndCorrect_face(id_face+1) = splitapply(@(x) mean(x, 'omitnan'),first_2ndcorrect_allsubs,g_vectors_face);
Mean2ndCorrect_person(id_person+1) = splitapply(@(x) mean(x, 'omitnan'),first_2ndcorrect_allsubs,g_vectors_person);
Mean2ndCorrect_place(id_place+1) = splitapply(@(x) mean(x, 'omitnan'),first_2ndcorrect_allsubs,g_vectors_place);

Mean3rdCorrect_face(id_face+1) = splitapply(@(x) mean(x, 'omitnan'),first_3rdcorrect_allsubs,g_vectors_face);
Mean3rdCorrect_person(id_person+1) = splitapply(@(x) mean(x, 'omitnan'),first_3rdcorrect_allsubs,g_vectors_person);
Mean3rdCorrect_place(id_place+1) = splitapply(@(x) mean(x, 'omitnan'),first_3rdcorrect_allsubs,g_vectors_place);

MeanCorrectRej_face(id_face+1) = splitapply(@(x) mean(x, 'omitnan'),first_correctrej_allsubs,g_vectors_face);
MeanCorrectRej_person(id_person+1) = splitapply(@(x) mean(x, 'omitnan'),first_correctrej_allsubs,g_vectors_person);
MeanCorrectRej_place(id_place+1) = splitapply(@(x) mean(x, 'omitnan'),first_correctrej_allsubs,g_vectors_place);



mkdir("imgs/Revision_ExtraNew");

target_roi_ids = [16 17 18 19 20 21]; % PRC and hippocampus ids

%% Face figures

h1 = figure(1);

hold on;

% activation figures

for mtl_roi_id = target_roi_ids
    clf
    hold on;

    plot(MeanActivations_face(mtl_roi_id,:),'DisplayName','GroupAverage','LineWidth',5,'Color',[255/256, 183/256, 3/256, 0.5]);

    errorbar(MeanActivations_face(mtl_roi_id,:),StdErrActivations_face(mtl_roi_id,:),'.','HandleVisibility','off','Color',[2/256, 48/256, 71/256],'LineWidth',2.5);
    set(gca,'xtick',[1:5],'xticklabel',[0:4]);
    ax = gca;
    ax.XAxis.FontSize = 10;
    ax.YAxis.FontSize = 10;

    ax.YAxis.Limits = [-0.01 0.03];
    ax.XAxis.Limits = [0.5 4.5];
    yline(0,':');

    title(sprintf('%s',roi_vectors_act{mtl_roi_id}));
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_all")
        title("hippocampus");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_lh")
        title("hippocampus-lh");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_rh")
        title("hippocampus-rh");
    end
     if strcmp(roi_vectors_act{mtl_roi_id},"PRC_lh")
        title("PRC-lh");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"PRC_rh")
        title("PRC-rh");
    end
    %xlabel('No. of correct classifiers (0-8)','FontSize',15)
    xlabel('Distributed face feature representation (0-3)','FontSize',12)
    %ylabel('Mean Activation','FontSize',20)
    ylabel('Mean activation (normalized)','FontSize',12)
    %lgd = legend('Location','best');

    exportgraphics(h1,sprintf('imgs/%s/%s_%sActivation.jpg',trial_condition,'face',roi_vectors_act{mtl_roi_id}),'Resolution',300);
end

% accuracy figures

for mtl_roi_id = target_roi_ids
    clf
    hold on;

    plot(MeanAccuracies_face(mtl_roi_id,:),'DisplayName','GroupAverage','LineWidth',5,'Color',[33/256, 158/256, 188/256, 0.5]);

    errorbar(MeanAccuracies_face(mtl_roi_id,:),StdErrAccuracies_face(mtl_roi_id,:),'.','HandleVisibility','off','Color',[2/256, 48/256, 71/256],'LineWidth',2.5);
    set(gca,'xtick',[1:5],'xticklabel',[0:4]);
    ax = gca;
    ax.XAxis.FontSize = 10;
    ax.YAxis.FontSize = 10;

    ax.YAxis.Limits = [0.45 0.76];
    ax.XAxis.Limits = [0.5 4.5];
    yline(0.5,':');

    title(sprintf('%s',roi_vectors_act{mtl_roi_id}));
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_all")
        title("hippocampus");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_lh")
        title("hippocampus-lh");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_rh")
        title("hippocampus-rh");
    end
     if strcmp(roi_vectors_act{mtl_roi_id},"PRC_lh")
        title("PRC-lh");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"PRC_rh")
        title("PRC-rh");
    end
    %xlabel('No. of correct classifiers (0-8)','FontSize',15)
    xlabel('Distributed face feature representation (0-3)','FontSize',12)
    %ylabel('Mean Activation','FontSize',20)
    ylabel('Mean face classification accuracy','FontSize',12)
    %lgd = legend('Location','best');

    exportgraphics(h1,sprintf('imgs/%s/%s_%sAccuracy.jpg',trial_condition,'face',roi_vectors_act{mtl_roi_id}),'Resolution',300);
end

%% Person figures

h1 = figure(1);

hold on;

% activation figures

for mtl_roi_id = target_roi_ids
    clf
    hold on;

    plot(MeanActivations_person(mtl_roi_id,:),'DisplayName','GroupAverage','LineWidth',5,'Color',[255/256, 183/256, 3/256, 0.5]);

    errorbar(MeanActivations_person(mtl_roi_id,:),StdErrActivations_person(mtl_roi_id,:),'.','HandleVisibility','off','Color',[2/256, 48/256, 71/256],'LineWidth',2.5);
    set(gca,'xtick',[1:5],'xticklabel',[0:4]);
    ax = gca;
    ax.XAxis.FontSize = 10;
    ax.YAxis.FontSize = 10;

    ax.YAxis.Limits = [-0.01 0.03];
    ax.XAxis.Limits = [0.5 3.5];
    yline(0,':');

    title(sprintf('%s',roi_vectors_act{mtl_roi_id}));
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_all")
        title("hippocampus");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_lh")
        title("hippocampus-lh");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_rh")
        title("hippocampus-rh");
    end
     if strcmp(roi_vectors_act{mtl_roi_id},"PRC_lh")
        title("PRC-lh");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"PRC_rh")
        title("PRC-rh");
    end
    %xlabel('No. of correct classifiers (0-8)','FontSize',15)
    xlabel('Distributed body feature representation (0-2)','FontSize',12)
    %ylabel('Mean Activation','FontSize',20)
    ylabel('Mean activation (normalized)','FontSize',12)
    %lgd = legend('Location','best');

    exportgraphics(h1,sprintf('imgs/%s/%s_%sActivation.jpg',trial_condition,'person',roi_vectors_act{mtl_roi_id}),'Resolution',300);
end

% accuracy figures

for mtl_roi_id = target_roi_ids
    clf
    hold on;

    plot(MeanAccuracies_person(mtl_roi_id,:),'DisplayName','GroupAverage','LineWidth',5,'Color',[33/256, 158/256, 188/256, 0.5]);

    errorbar(MeanAccuracies_person(mtl_roi_id,:),StdErrAccuracies_person(mtl_roi_id,:),'.','HandleVisibility','off','Color',[2/256, 48/256, 71/256],'LineWidth',2.5);
    set(gca,'xtick',[1:5],'xticklabel',[0:4]);
    ax = gca;
    ax.XAxis.FontSize = 10;
    ax.YAxis.FontSize = 10;

    ax.YAxis.Limits = [0.45 0.76];
    ax.XAxis.Limits = [0.5 3.5];
    yline(0.5,':');

    title(sprintf('%s',roi_vectors_act{mtl_roi_id}));
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_all")
        title("hippocampus");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_lh")
        title("hippocampus-lh");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_rh")
        title("hippocampus-rh");
    end
     if strcmp(roi_vectors_act{mtl_roi_id},"PRC_lh")
        title("PRC-lh");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"PRC_rh")
        title("PRC-rh");
    end
    %xlabel('No. of correct classifiers (0-8)','FontSize',15)
    xlabel('Distributed body feature representation (0-2)','FontSize',12)
    %ylabel('Mean Activation','FontSize',20)
    ylabel('Mean person classification accuracy','FontSize',12)
    %lgd = legend('Location','best');

    exportgraphics(h1,sprintf('imgs/%s/%s_%sAccuracy.jpg',trial_condition,'person',roi_vectors_act{mtl_roi_id}),'Resolution',300);
end

%% PLace figures

h1 = figure(1);

hold on;

% activation figures

for mtl_roi_id = target_roi_ids
    clf
    hold on;

    plot(MeanActivations_place(mtl_roi_id,:),'DisplayName','GroupAverage','LineWidth',5,'Color',[255/256, 183/256, 3/256, 0.5]);

    errorbar(MeanActivations_place(mtl_roi_id,:),StdErrActivations_place(mtl_roi_id,:),'.','HandleVisibility','off','Color',[2/256, 48/256, 71/256],'LineWidth',2.5);
    set(gca,'xtick',[1:5],'xticklabel',[0:4]);
    ax = gca;
    ax.XAxis.FontSize = 10;
    ax.YAxis.FontSize = 10;

    ax.YAxis.Limits = [-0.01 0.03];
    ax.XAxis.Limits = [0.5 4.5];
    yline(0,':');

    title(sprintf('%s',roi_vectors_act{mtl_roi_id}));
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_all")
        title("hippocampus");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_lh")
        title("hippocampus-lh");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_rh")
        title("hippocampus-rh");
    end
     if strcmp(roi_vectors_act{mtl_roi_id},"PRC_lh")
        title("PRC-lh");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"PRC_rh")
        title("PRC-rh");
    end
    %xlabel('No. of correct classifiers (0-8)','FontSize',15)
    xlabel('Distributed place feature representation (0-3)','FontSize',12)
    %ylabel('Mean Activation','FontSize',20)
    ylabel('Mean activation (normalized)','FontSize',12)
    %lgd = legend('Location','best');

    exportgraphics(h1,sprintf('imgs/%s/%s_%sActivation.jpg',trial_condition,'place',roi_vectors_act{mtl_roi_id}),'Resolution',300);
end

% accuracy figures

for mtl_roi_id = target_roi_ids
    clf
    hold on;

    plot(MeanAccuracies_place(mtl_roi_id,:),'DisplayName','GroupAverage','LineWidth',5,'Color',[33/256, 158/256, 188/256, 0.5]);

    errorbar(MeanAccuracies_place(mtl_roi_id,:),StdErrAccuracies_place(mtl_roi_id,:),'.','HandleVisibility','off','Color',[2/256, 48/256, 71/256],'LineWidth',2.5);
    set(gca,'xtick',[1:5],'xticklabel',[0:4]);
    ax = gca;
    ax.XAxis.FontSize = 10;
    ax.YAxis.FontSize = 10;

    ax.YAxis.Limits = [0.45 0.76];
    ax.XAxis.Limits = [0.5 4.5];
    yline(0.5,':');

    title(sprintf('%s',roi_vectors_act{mtl_roi_id}));
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_all")
        title("hippocampus");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_lh")
        title("hippocampus-lh");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_rh")
        title("hippocampus-rh");
    end
     if strcmp(roi_vectors_act{mtl_roi_id},"PRC_lh")
        title("PRC-lh");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"PRC_rh")
        title("PRC-rh");
    end
    %xlabel('No. of correct classifiers (0-8)','FontSize',15)
    xlabel('Distributed place feature representation (0-3)','FontSize',12)
    %ylabel('Mean Activation','FontSize',20)
    ylabel('Mean place classification accuracy','FontSize',12)
    %lgd = legend('Location','best');

    exportgraphics(h1,sprintf('imgs/%s/%s_%sAccuracy.jpg',trial_condition,'place',roi_vectors_act{mtl_roi_id}),'Resolution',300);
end


%% Sum of sum figures

h1 = figure(1);

hold on;

% activation figures

for mtl_roi_id = target_roi_ids
    clf
    hold on;

    plot(MeanActivations_sum(mtl_roi_id,:),'DisplayName','GroupAverage','LineWidth',5,'Color',[255/256, 183/256, 3/256, 0.5]);

    errorbar(MeanActivations_sum(mtl_roi_id,:),StdErrActivations_sum(mtl_roi_id,:),'.','HandleVisibility','off','Color',[2/256, 48/256, 71/256],'LineWidth',2.5);
    set(gca,'xtick',[1:9],'xticklabel',[0:8]);
    ax = gca;
    ax.XAxis.FontSize = 10;
    ax.YAxis.FontSize = 10;

    % ax.YAxis.Limits = [-0.01 0.03];
     ax.XAxis.Limits = [0.5 9.5];
    yline(0,':');

    title(sprintf('%s',roi_vectors_act{mtl_roi_id}));
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_all")
        title("hippocampus");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_lh")
        title("hippocampus-lh");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"hippo_rh")
        title("hippocampus-rh");
    end
     if strcmp(roi_vectors_act{mtl_roi_id},"PRC_lh")
        title("PRC-lh");
    end
    if strcmp(roi_vectors_act{mtl_roi_id},"PRC_rh")
        title("PRC-rh");
    end
    %xlabel('No. of correct classifiers (0-8)','FontSize',15)
    xlabel('Distributed visual feature representation (0-8)','FontSize',12)
    %ylabel('Mean Activation','FontSize',20)
    ylabel('Mean activation (normalized)','FontSize',12)
    %lgd = legend('Location','best');

    exportgraphics(h1,sprintf('imgs/%s/%s_%sActivation.jpg',trial_condition,'sum_of_sum',roi_vectors_act{mtl_roi_id}),'Resolution',300);
end


%% linear regression models
%[11 12 13 14 15] hippocampus subfields
disp("Activation (3 features):")
for mtl_roi_id =  [16 19] %target_roi_ids
    Y_vector = a_vectors_allsubs(mtl_roi_id,:);
    fprintf(roi_vectors_act{mtl_roi_id})
    Regression_table = table(Y_vector', sum_vector_face_allsubs', sum_vector_person_allsubs', sum_vector_place_allsubs', RT_vector_allsubs', subnum_allsubs', a_vectors_allsubs(22,:)', 'VariableNames', ["ROI_a", "face_c", "person_c", "place_c","RT","subjID","wmActivation"]);
    Regression_table.subjID = categorical(Regression_table.subjID);
    fit = fitlm(Regression_table,"ROI_a~face_c+person_c+place_c+RT+wmActivation+subjID") % note that there is an additional factor for activation regression: white matter activation
end

disp("Activation: (sum of sum)")
for mtl_roi_id =  [16 19] %target_roi_ids
    Y_vector = a_vectors_allsubs(mtl_roi_id,:);
    fprintf(roi_vectors_act{mtl_roi_id})
    Regression_table = table(Y_vector', sum_of_sum_vector_allsubs', RT_vector_allsubs', subnum_allsubs', a_vectors_allsubs(22,:)', 'VariableNames', ["ROI_a", "sum_c", "RT","subjID","wmActivation"]);
    Regression_table.subjID = categorical(Regression_table.subjID);
    fit = fitlm(Regression_table,"ROI_a~sum_c+RT+wmActivation+subjID") % note that there is an additional factor for activation regression: white matter activation
end

disp("Face classification:")
for mtl_roi_id = [16 19] %target_roi_ids
    Y_vector = c_vectors_face_allsubs(mtl_roi_id,:);
    fprintf(roi_vectors_act{mtl_roi_id})
    Regression_table = table(Y_vector', sum_vector_face_allsubs', sum_vector_person_allsubs', sum_vector_place_allsubs', RT_vector_allsubs', subnum_allsubs', a_vectors_allsubs(22,:)', 'VariableNames', ["ROI_a", "face_c", "person_c", "place_c","RT","subjID","wmActivation"]);
    Regression_table.subjID = categorical(Regression_table.subjID);
    fit = fitlm(Regression_table,"ROI_a~face_c+person_c+place_c+RT+wmActivation+subjID") % note that there is an additional factor for activation regression: white matter activation
end

disp("Person classification:")
for mtl_roi_id = [16 19] %target_roi_ids
    Y_vector = c_vectors_person_allsubs(mtl_roi_id,:);
    fprintf(roi_vectors_act{mtl_roi_id})
    Regression_table = table(Y_vector', sum_vector_face_allsubs', sum_vector_person_allsubs', sum_vector_place_allsubs', RT_vector_allsubs', subnum_allsubs', a_vectors_allsubs(22,:)', 'VariableNames', ["ROI_a", "face_c", "person_c", "place_c","RT","subjID","wmActivation"]);
    Regression_table.subjID = categorical(Regression_table.subjID);
    fit = fitlm(Regression_table,"ROI_a~face_c+person_c+place_c+RT+wmActivation+subjID") % note that there is an additional factor for activation regression: white matter activation
end

disp("Place classification:")
for mtl_roi_id = [16 19] %target_roi_ids
    Y_vector = c_vectors_place_allsubs(mtl_roi_id,:);
    fprintf(roi_vectors_act{mtl_roi_id})
    Regression_table = table(Y_vector', sum_vector_face_allsubs', sum_vector_person_allsubs', sum_vector_place_allsubs', RT_vector_allsubs', subnum_allsubs', a_vectors_allsubs(22,:)', 'VariableNames', ["ROI_a", "face_c", "person_c", "place_c","RT","subjID","wmActivation"]);
    Regression_table.subjID = categorical(Regression_table.subjID);
    fit = fitlm(Regression_table,"ROI_a~face_c+person_c+place_c+RT+wmActivation+subjID") % note that there is an additional factor for activation regression: white matter activation
end

%%
function out = getVarName(var)
    out = inputname(1);
end