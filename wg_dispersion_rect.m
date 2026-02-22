function D = wg_dispersion_rect(a, b, modeType, m, n, f_Hz, er, mur)
%WG_DISPERSION_RED Dispersion for one rectangular WG mode.
%
% Return struct with:
% fc_Hz, beta_radpm, Z_ohm, vg_mps, isPropagating

c0 = 299792458;
mu0 = 4*pi*1e-7
eps0 = 1/(mu0*c0^2);

mu = mu0*mur;
eps = eps0*er;

c = 1/sqrt(mu*eps);

w = 2*pi*f_Hz;
k = w*sqrt(mu*eps);

kc = sqrt((m*pi/a)^2 + (n*pi/b)^2);
fc = (c/(2*pi))*kc;

beta2 = k.^2 - kc^2;
isProp = beta2 > 0;

beta = zeros(size(f_Hz));
beta(isProp) = sqrt(beta2(isProp));
beta(~isProp) = 0; % non-propagating region

% Wave impedance:
% TE: Z_TE = w*mu / beta
% TM: Z_TM = beta / (w*eps)
Z = nan(size(f_Hz));
switch upper(modeType)
    case "TE"
        Z(isProp) = (w(isProp).*mu) ./ beta(isProp);
    case "TM"
        Z(isProp) = beta(isProp) ./ (w(isProp).*eps);
    otherwise
        error("modeType must be 'TE' or 'TM'");
end

% Group velocity (for hollow/filled guide): vg = c^2 * beta / w
vg = nan(size(f_Hz));
vg(isProp) = (c^2) .* beta(isProp) ./ w(isProp);

D = struct();
D.fc_Hz = fc;
D.beta_radpm = beta;
D.Z_ohm = Z;
D.vg_mps = vg;
D.isPropagating = isProp;
end



