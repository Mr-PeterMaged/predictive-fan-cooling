function r = simulate_house(h,w,ctrl,opt)
%SIMULATE_HOUSE  One year at 5 min steps.
% ctrl: 'off'  windows closed, no fan
%       'rule' fan when it is cooler outside and the house is above opt.low
%       'mpc'  every hour simulates 24 h ahead for 13 plans and applies the cheapest
% opt.ac true adds an air conditioner; opt.err is the forecast error (C, 1 sigma).
if nargin<4, opt = struct(); end
d = struct('low',22,'ac',false,'err',1.5,'seed',1); f = fieldnames(d); for k = 1:4, if ~isfield(opt,f{k}), opt.(f{k}) = d.(f{k}); end, end
dt = 300; m = 12; N = numel(w.T); T2 = [w.T;w.T(1:25)]; G2 = [w.G;w.G(1:25)];
rs = RandStream('mt19937ar','Seed',opt.seed); Ta = [1;1]*max(20,min(26,mean(w.T(1:240)))); Tm = Ta;
r.Top = zeros(N,2); r.n = zeros(N*m,1); r.fan = zeros(N,1); r.ac = zeros(N,1); n = 0; H = 24;
low = [18 19 20 21 22 23 24]; P = [0 low low;0 0.5*ones(1,7) ones(1,7)]; P = P(:,[1:4 6:8 9:11 13:15]); lowNow = opt.low; nMax = 1;
for k = 1:N
    if ctrl=="mpc"
        if max(Ta)<21.5&&T2(k)<20, lowNow = 99;                % cold house: nothing to decide
        else
            e = opt.err*filter(sqrt(1-0.9^2),[1 -0.9],randn(rs,H+1,1)).*min(1,(0:H)'/6); % error grows with lead time
            [lowNow,nMax] = plan(h,Ta,Tm,T2(k:k+H)+e,G2(k:k+H),P,opt.ac);
        end
    end
    for j = 1:m
        a = (j-1)/m; To = (1-a)*T2(k)+a*T2(k+1); G = (1-a)*G2(k)+a*G2(k+1);
        if ctrl=="off", n = 0; else, n = nMax*fan_on(mean(Ta),mean((Ta+Tm)/2),To,lowNow,n>0); end
        [Ta,Tm,q] = house_step(h,Ta,Tm,To,G,n,dt,opt.ac);
        r.n((k-1)*m+j) = n; r.fan(k) = r.fan(k)+h.Pfull*n^3*dt/3.6e6; r.ac(k) = r.ac(k)+q/h.cop(To)*dt/3.6e6;
    end
    r.Top(k,:) = (Ta+Tm)'/2;                                   % operative temperature
end
t = mean(r.Top,2); r.hot = sum(t>h.hi+0.05); r.degh = sum(max(t-h.hi,0)); r.cold = sum(max(h.lo-t,0)&r.fan>0); r.kwh = sum(r.fan)+sum(r.ac);
end

function on = fan_on(Ti,Top,To,low,was)
on = (Ti-To>1.5-0.7*was)&(Top>low-0.3*was);
end

function [low,nm] = plan(h,Ta,Tm,T,G,P,ac)
M = size(P,2); Ta = repmat(Ta,1,M); Tm = repmat(Tm,1,M); J = zeros(1,M); was = false(1,M); dt = 1800;
for k = 1:numel(T)-1
    for a = [0 0.5]
        To = (1-a)*T(k)+a*T(k+1); g = (1-a)*G(k)+a*G(k+1);
        Top = mean(Ta+Tm)/2; was = fan_on(mean(Ta),Top,To,P(1,:),was)&P(2,:)>0; n = P(2,:).*was;
        [Ta,Tm,q] = house_step(h,Ta,Tm,To,g,n,dt,ac); Top = mean(Ta+Tm)/2;
        J = J+dt/3600*(max(Top-h.hi+0.3,0)+2*max(h.lo-Top,0).*was)*(1-0.9*ac)+(h.Pfull*n.^3*0.7+q/h.cop(To))*dt/3.6e6;
    end
end
J = J+0.15*max(mean(Tm)-23,0)*(1+ac);                          % value of a cool building at the horizon
[~,i] = min(J); low = P(1,i); nm = P(2,i);
end
