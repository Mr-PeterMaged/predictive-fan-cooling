function h = house_params()
%HOUSE_PARAMS  Two-zone 100 m^2 house (south and north), fan and air conditioner.
% Assumed values for a heavy masonry house with modest insulation.
h.Ca = [1;1]*1.1e6;        % air and furniture, J/K per zone
h.Cm = [1;1]*2.0e7;        % walls and floor slab, J/K per zone
h.Gam = [1;1]*900;         % air to mass, W/K
h.Go = [55;55];            % windows and leakage, W/K
h.Gw = [90;90];            % opaque envelope: outside surface to mass, W/K
h.Gz = 60;                 % doorway air exchange between zones, W/K
h.win = [1.2;0.6];         % effective solar aperture, m^2 (shaded; south, north)
h.sol = 0.3/20;            % surface absorptance / outside film, K per W/m^2
h.gain = [220;180];        % people and appliances, W
% Whole-house exhaust fan against windows, louvre and attic vents. Fan curve scales with speed n:
%   dP = dPmax*n^2*(1-(Q/(n*Qmax))^2),  house: dP = rho/2*(Q/CdA)^2
rho = 1.18; dPmax = 120; Qmax = 1.2; CdA = 0.25; eta = 0.10; % low efficiency: near free delivery
k = rho/2/CdA^2; h.Qfull = Qmax*sqrt(dPmax/(dPmax+k*Qmax^2)); % m^3/s at n = 1, linear in n
h.Pfull = k*h.Qfull^3/eta;                                      % W at n = 1, cubic in n
h.rhoc = rho*1006; h.fanCurve = [dPmax Qmax k];
h.hi = 27; h.lo = 20;      % comfort limits, C
h.cop = @(To) max(2,4.3-0.08*(To-25));                        % air conditioner
end
