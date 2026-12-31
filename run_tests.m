function run_tests()
%RUN_TESTS  Steady state, energy balance, fan curve, and agreement with Simscape.
h = house_params(); T = [25;25]; M = T;
for k = 1:40000, [T,M] = house_step(h,T,M,30,0,0,3600,false); end
% 1. Hand calculation: all heat gained must leave through the envelope
Gm = h.Gam.*h.Gw./(h.Gam+h.Gw); A = diag(h.Go+Gm+h.Gz)-h.Gz*[0 1;1 0]; Tx = 30+A\h.gain;
report('steady air temperature error',max(abs(T-Tx)),1e-3,'C');
% 2. Fan operating point satisfies both the fan curve and the house resistance
c = h.fanCurve; Q = 0.6*h.Qfull; report('fan curve mismatch',abs(c(1)*0.36*(1-(Q/(0.6*c(2)))^2)-c(3)*Q^2),1e-9,'Pa');
% 3. Halving the time step changes little
w = load_city('Cairo'); T1 = [27;26]; M1 = T1; T2 = T1; M2 = M1; d = 0;
for k = 4400:4600, for j = 1:12, n = double(j>6); [T1,M1] = house_step(h,T1,M1,w.T(k),w.G(k),n,300,false); for q = 1:2, [T2,M2] = house_step(h,T2,M2,w.T(k),w.G(k),n,150,false); end, d = max(d,max(abs(T1-T2))); end, end %#ok<ALIGN>
report('step-size error',d,0.1,'C');
% 4. Air conditioner heat equals the energy balance over a closed week
Ta = [27;27]; Tm = Ta; E = 0; q = 0; for k = 4400:4567, for j = 1:12 %#ok<ALIGN>
    T0 = Ta; M0 = Tm; [Ta,Tm,a] = house_step(h,Ta,Tm,w.T(k),w.G(k),0,300,true); q = q+a*300; Tv = (T0+Ta)/2; Mv = (M0+Tm)/2;
    E = E+300*sum(h.Go.*(w.T(k)-Tv)+h.Gw.*(w.T(k)+h.sol*w.G(k)-Mv)+h.win*w.G(k)+h.gain)-sum(h.Ca.*(Ta-T0)+h.Cm.*(Tm-M0)); end, end
report('cooling energy balance error',100*abs(q/E-1),1,'%');
% 5. Closed-loop Simscape model over ten summer days
x = verify_simscape(); report('difference to Simscape, RMS',x.rms,0.1,'C'); report('fan hours difference',100*x.fan,2,'%');
end
function report(n,v,lim,u), s = {'FAIL','PASS'}; fprintf('%s %s: %.3g %s (limit %g)\n',s{(v<=lim)+1},n,v,u,lim); assert(v<=lim,'%s',n); end
