function R = run_cities()
%RUN_CITIES  Whole year 2023 in 15 cities: closed house, fan rule, predictive fan,
% each without and with an air conditioner. Uses parallel workers if available.
d = dir(fullfile(fileparts(mfilename('fullpath')),'data','*.csv')); names = erase({d.name},'.csv'); n = numel(names); h = house_params();
X = zeros(n,12);
parfor i = 1:n
    w = load_city(names{i}); a = struct('ac',true,'low',22);
    c = simulate_house(h,w,'off'); r = simulate_house(h,w,'rule'); m = simulate_house(h,w,'mpc'); %#ok<PFBNS>
    ca = simulate_house(h,w,'off',a); ra = simulate_house(h,w,'rule',a); ma = simulate_house(h,w,'mpc',a);
    X(i,:) = [c.hot r.hot m.hot c.degh r.degh m.degh r.kwh m.kwh ca.kwh ra.kwh ma.kwh 100*sum(ma.fan(w.dew>18))/max(sum(ma.fan),eps)];
end
[~,o] = sort(X(:,9)-X(:,11),'descend'); X = X(o,:); names = strrep(names(o),'_',' ');
fprintf('%-12s | hours above 27 C: closed rule predictive | fan kWh rule pred | cooling kWh: AC, AC+rule, AC+pred (saving) | humid fan energy\n','City');
for i = 1:n
    fprintf('%-12s | %5.0f %5.0f %5.0f | %4.0f %4.0f | %5.0f %5.0f %5.0f (%3.0f%%) | %3.0f%%\n',names{i},X(i,[1:3 7:11]),100*(1-X(i,11)/max(X(i,9),eps)),X(i,12));
end
s = sum(X(:,9:11)); fprintf('all cities: AC %.0f, AC+rule %.0f, AC+predictive %.0f kWh; fan energy rule %.0f, predictive %.0f\n',s,sum(X(:,7)),sum(X(:,8)));
f = figure('Visible','off','Position',[0 0 1050 420]);
subplot(1,2,1); barh(X(end:-1:1,[1 3])); set(gca,'YTick',1:n,'YTickLabel',names(end:-1:1)); xlabel('Hours above 27 C in 2023'); legend('Closed house','Predictive fan','Location','southeast'); grid on; title('No air conditioner');
subplot(1,2,2); barh(X(end:-1:1,[9 11])); set(gca,'YTick',1:n,'YTickLabel',names(end:-1:1)); xlabel('Cooling electricity (kWh per year)'); legend('Air conditioner','With predictive fan','Location','southeast'); grid on; title('With air conditioner');
print(f,'-dpng','-r130','results/cities.png'); R.X = X; R.names = names;
end
