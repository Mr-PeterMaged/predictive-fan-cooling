function x = verify_simscape()
%VERIFY_SIMSCAPE  Fast model against the Simscape house, both running their own thermostat.
h = house_params(); w = load_city('Cairo'); K = 24*190; D = 240; t = (0:D)'*3600; T0 = 28; low = 22;
in = Simulink.SimulationInput('house_fan'); outT = (0:300:D*3600)';
v = {'h',h,'wx',[t w.T(K+(0:D))+273.15 w.G(K+(0:D))],'T0',T0,'low',low,'outT',outT}; for i = 1:2:numel(v), in = in.setVariable(v{i},v{i+1}); end
load_system(fullfile(fileparts(mfilename('fullpath')),'house_fan.slx')); o = sim(in); Y = interp1(o.tout,o.yout,outT);
Ta = [T0;T0]; Tm = Ta; n = 0; F = zeros(numel(outT),3);
for k = 1:numel(outT)
    To = interp1(t,w.T(K+(0:D)),outT(k)); G = interp1(t,w.G(K+(0:D)),outT(k)); Top = mean(Ta+Tm)/2;
    n = double(mean(Ta)-To>1.5-0.7*n && Top>low-0.3*n); F(k,:) = [(Ta+Tm)'/2 n]; [Ta,Tm] = house_step(h,Ta,Tm,To,G,n,300,false);
end
S = [Y(:,1:2)-273.15 Y(:,5)]; x.rms = sqrt(mean(mean((S(:,1:2)-F(:,1:2)).^2))); x.fan = abs(sum(S(:,3))/sum(F(:,3))-1);
f = figure('Visible','off','Position',[0 0 950 360]); d = outT/86400; plot(d,S(:,1),'LineWidth',3,'Color',[.7 .8 1]); hold on; plot(d,F(:,1),'k--',d,interp1(t,w.T(K+(0:D)),outT),'LineWidth',1); grid on;
xlabel('Day (from 10 July 2023)'); ylabel('Temperature (C)'); legend('House, Simscape','House, fast model','Outside','Location','best'); title('South zone, Cairo, fan thermostat');
print(f,'-dpng','-r130','results/verification.png'); close_system('house_fan',0);
end
