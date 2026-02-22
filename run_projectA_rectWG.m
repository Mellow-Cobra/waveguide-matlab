clear; clc; close all;

% ===== Choose waveguide =====
% Example: WR-90 (X-band) internal dims approx:
% a = 0.900 in = 22.86 mm
% b = 0.400 in = 10.16 mm
a = 22.86e-3;
b = 10.16e-3;

% Filling Material
er = 1; %air
mur = 1;


% ===== Generate cutoff table =====
m_max = 5;
n_max = 5;
T = wg_modes_rect(a, b, m_max, n_max, er, mur);

disp("Lowest 15 cutoffs:")
disp(T(1:15,:));

% ===== Frequency sweep =====
fGHz = linspace(5, 18, 2001); % X-band-ish sweep with margin
f = fGHz*1e9;

% ===== Pick some modes to plot =====
modesToPlot = { ...
    "TE",1,0; ...
    "TE",2,0; ...
    "TE",0,1;...
    "TM",1,1 ...
    };
% ===== Plot: cutoff ladder =====
figure;
fcGHz = T.fc_Hz/1e9;
stem(fcGHz(1:20), 1:20, 'filled');
xlabel("Cutoff frequency (GHz)");
ylabel("Mode rank (lowest first)");
title("Rectangular waveguide cutoff ladder (frist 20 modes)");
grid on;

% ===== Plot: beta(f) =====
figure;
hold on; grid on;
leg = strings(size(modesToPlot,1),1);

for i = 1:size(modesToPlot,1)
    type = modesToPlot{i,1};
    m =  modesToPlot{i,2};
    n = modesToPlot{i,3};

    D = wg_dispersion_rect(a,b,type,m,n,f,er,mur);

    beta = D.beta_radpm;
    plot(fGHz, beta); % rad/m vs GHz

    leg(i) = sprintf("%s%d%d (fc=%.2f GHz)", type, m, n, D.fc_Hz/1e9);
end

xlabel("Frequency (GHz)");
ylabel("\beta (rad/m)");
title("\beta(f) for selected modes");
legend(leg, 'Location', 'northwest');


% ===== Plot: wave impedance =====
figure;
hold on; grid on;

for i = 1:size(modesToPlot,1)
    type = modesToPlot{i,1};
    m = modesToPlot{i,2};
    n  = modesToPlot{i,3};

    D = wg_dispersion_rect(a,b,type,m,n,f,er,mur);

    plot(fGHz, D.vg_mps/1e8); % scaled for readability
end

xlabel("Frequency (GHz)");
ylabel("Group velocity v_g (x10^8 m/z)");
title("Group velocity vs frequency (propagating region)");
legend(leg, 'Location', 'southwest');

% ===== Quick sanity check for WR-90 TE10 cutoff =====
% Expected TE10 cutofff ~ 6.56 GHz for WR-90 in air
idxTE10 = find(strcmp(T.Type, "TE") & T.m==1 & T.n==0, 1);
fprintf("\nSanity check: TE10 cutoff = %.4f GHz\n", T.fc_Hz(idxTE10)/1e9);