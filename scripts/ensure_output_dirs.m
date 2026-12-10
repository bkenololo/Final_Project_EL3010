function out = ensure_output_dirs(cfg)
%ENSURE_OUTPUT_DIRS Separate demo output from actual recording results.
root = cfg.projectRoot;
out.figures = fullfile(root,'results','figures',cfg.mode);
out.metrics = fullfile(root,'results','metrics',cfg.mode);
out.audio = fullfile(root,'audio','enhanced',cfg.mode);
out.noisy = fullfile(root,'audio','noisy',cfg.mode);
for pathCell = {out.figures,out.metrics,out.audio,out.noisy}
    folder = pathCell{1};
    if ~isfolder(folder)
        mkdir(folder);
    end
end
end
