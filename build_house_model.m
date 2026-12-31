function build_house_model()
%BUILD_HOUSE_MODEL  Generate house_fan.slx: Simscape house, fan thermostat, closed loop.
% Run-time variables: h, wx = [time To(K) G], T0 (C), low (C).
m = 'house_fan'; f = fullfile(fileparts(mfilename('fullpath')),[m '.slx']);
if bdIsLoaded(m), close_system(m,0); end
if exist(f,'file'), delete(f); end                          % generated file
load_system('nesl_utility'); load_system('fl_lib'); new_system(m);
a = @(lib,n,x,y,varargin) add_block(lib,[m '/' n],'Position',[x y x+60 y+40],varargin{:}); w = @(x,y) add_line(m,x,y,'autorouting','on');
a('simulink/Sources/From Workspace','Weather',30,60,'VariableName','wx'); a('simulink/Signal Routing/Demux','split',120,60,'Outputs','2'); w('Weather/1','split/1');
a('nesl_utility/Simulink-PS Converter','To',220,40,'Unit','K'); a('nesl_utility/Simulink-PS Converter','G',220,100,'Unit','W/m^2'); a('nesl_utility/Simulink-PS Converter','n',220,160,'Unit','1');
w('split/1','To/1'); w('split/2','G/1');
nm = {'South zone','North zone'};
for k = 1:2
    b = a('nesl_utility/Simscape Component',nm{k},380,40+160*(k-1)); set_param(b,'SourceFile','house_zone');
    for q = {'Ca','Cm','Gam','Go','Gw','win','gain'}, set_param(b,q{1},sprintf('h.%s(%d)',q{1},k)); end
    set_param(b,'sol','h.sol','Gfan','h.rhoc*h.Qfull/2');
    for q = {'Ta','Tm'}, set_param(b,[q{1} '_specify'],'on',[q{1} '_priority'],'High',q{1},'T0+273.15'); end
    c = {'To','G','n'}; for j = 1:3, w([c{j} '/RConn1'],sprintf('%s/LConn%d',nm{k},j)); end
    o = {'Top','Tair'}; for j = 1:2
        s = sprintf('%s%d',o{j},k); a('nesl_utility/PS-Simulink Converter',s,520,40+160*(k-1)+60*(j-1),'Unit','K'); w(sprintf('%s/RConn%d',nm{k},j+1),[s '/LConn1']);
    end
end
a('fl_lib/Thermal/Thermal Elements/Thermal Resistance','Doorway',380,130,'resistance','1/h.Gz');
w('South zone/RConn1','Doorway/LConn1'); w('Doorway/RConn1','North zone/RConn1');
a('nesl_utility/Solver Configuration','Solver',380,280); w('Solver/RConn1','North zone/RConn1');
a('simulink/Signal Routing/Mux','temps',640,120,'Inputs','4'); i = 0; for s = {'Top1','Top2','Tair1','Tair2'}, i = i+1; w([s{1} '/1'],sprintf('temps/%d',i)); end
a('simulink/User-Defined Functions/MATLAB Function','Fan thermostat',760,60);
ch = find(sfroot,'-isa','Stateflow.EMChart','Path',[m '/Fan thermostat']); ch.ChartUpdate = 'DISCRETE'; ch.SampleTime = '300';
ch.Script = sprintf(['function n = thermostat(T,To,low)\n%%#codegen\n%% On when it is cooler outside and the house is above its lower target.\n' ...
    'persistent was\nif isempty(was), was = 0; end\nTop = (T(1)+T(2))/2-273.15; Ti = (T(3)+T(4))/2;\n' ...
    'was = double(Ti-To>1.5-0.7*was && Top>low-0.3*was); n = was;\nend\n']);
a('simulink/Sources/Constant','low',640,200,'Value','low');
w('temps/1','Fan thermostat/1'); w('split/1','Fan thermostat/2'); w('low/1','Fan thermostat/3'); w('Fan thermostat/1','n/1');
a('simulink/Sinks/Out1','T',860,140); a('simulink/Sinks/Out1','speed',860,60); w('temps/1','T/1'); w('Fan thermostat/1','speed/1');
set_param(m,'Solver','ode23t','RelTol','1e-6','MaxStep','300','SaveFormat','Array','SaveOutput','on','SaveTime','on','ReturnWorkspaceOutputs','on', ...
    'OutputOption','SpecifiedOutputTimes','OutputTimes','outT','StopTime','outT(end)');
save_system(m,f); close_system(m);
end
