% In this step, we cauclated the temporal signal-to-noise ratio for each
% vertex in the fsaverage space for seach participant each run session.
% In preparation for the tSNR comparsion between left and right hemisphere
% ROIs

% 9/13/24 by Yuetong Bai

clear;
hemisphere = ["lh","rh"];

mkdir('./data/matlab_data/tSNR');

for subj_id = 1:8
    
    resp = readtable(strcat('data/nsddata/ppdata/subj', num2str(subj_id,'%02d'),'/behav/responses.tsv'),'FileType','text','Delimiter','\t');
    session_num = size(resp,1) / 750;
    
    tSNR_lr = {};
    
    for hem_id = 1:2
        
        for session_id = 1:session_num
            [vol, M, mr_parms, volsz] = load_mgh(sprintf( 'data/subj%02d_beta_fsaverage/%s.betas_session%02d.mgh',subj_id,hemisphere(hem_id),session_id));
            fprintf('%02d %s session %d loaded \n',subj_id, hemisphere(hem_id), session_id)
            vol_2d = squeeze(vol);
            n_voxels = size(vol,1);
            tSNR_insession = abs(mean(vol_2d,2) ./ std(vol_2d,0,2));
            tSNR_lr{hem_id}(:,:,:,session_id) = reshape(tSNR_insession,[n_voxels,1,1]);
        end
        
        fprintf('Saving subj %02d %s \n', subj_id, hemisphere(hem_id))
        save_mgh(tSNR_lr{hem_id},sprintf('./data/matlab_data/tSNR/%s.tSNR_allsessions_subj%02d.mgh',hemisphere(hem_id),subj_id),M,mr_parms);
        
    end
end
