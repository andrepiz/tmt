%% TMT INSTALLATION %%

% MATLAB environment
if ispc
    
    op_sys = 'Windows';

    user_path = userpath;

elseif ismac
    
    op_sys = 'MacOS';

    user_path = userpath;

elseif isunix

    op_sys = 'Linux/UNIX';

    user_path = userpath; 
    if isempty(user_path)
        userpath(fullfile('/home',getenv('USER')))
        user_path = userpath;
    end

else

    error('Unknown operating system. TMT can not be installed :(');

end

if isfile("tmt_install.m")
    % SAVE INSTALL TO PATH
    if isfile(fullfile(user_path,"tmt_install.m"))
        delete(fullfile(user_path,"tmt_install.m"))
    end
    copyfile("tmt_install.m",user_path)
    % SAVE PATH TREE
    writelines(["function tmt_home_path = tmt_home()",join(["tmt_home_path = '",pwd,"';"],''),"end"],'tmt_home.m')
    if isfile(fullfile(user_path,"tmt_home.m"))
        delete(fullfile(user_path,"tmt_home.m"))
    end
    movefile('tmt_home.m',user_path)
end

% Path
addpath(genpath(tmt_home()))
if ~isfile(fullfile(tmt_home(), "tmt_install.m"))
    error('The registered tmt path is wrong. Please run again tmt_install() from TMT main directory')
end

% DISPLAY
fprintf(['*** TMT installed in ', op_sys, '. Have fun! ***\n'])