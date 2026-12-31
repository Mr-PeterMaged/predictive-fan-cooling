function [Ta,Tm,ac] = house_step(h,Ta,Tm,To,G,n,dt,useAC)
%HOUSE_STEP  Advance zone air (2xN) and mass (2xN) temperatures by dt seconds.
% Air follows its exact exponential for the step; n is 1xN fan speed (0-1).
Gf = h.rhoc*h.Qfull*n/2;                                       % W/K from outside air, per zone
S = h.Gam+h.Go+h.Gz+Gf;                                        % total conductance on the air
Teq = (h.Gam.*Tm+(h.Go+Gf).*To+h.Gz*Ta([2 1],:)+h.win*G+h.gain)./S;
e = exp(-dt*S./h.Ca); Tn = Teq+(Ta-Teq).*e; ac = zeros(1,size(Tn,2));
if useAC                                                       % ideal cooling holds the upper limit
    over = max(Tn-h.hi,0); ac = sum(over.*S./(1-e),1); Tn = Tn-over;
end
Tav = (Ta+Tn)/2; r = h.Gam+h.Gw; Tq = (h.Gam.*Tav+h.Gw.*(To+h.sol*G))./r;
Tm = Tq+(Tm-Tq).*exp(-dt*r./h.Cm); Ta = Tn;
end
