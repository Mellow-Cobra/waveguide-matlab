function T = wg_modes_rect(a, b, m_max, n_max, er, mur)
%WG_MODES_RECT Cutoff table for rectangular waveguide TE/TM modes.
%a, b : waveguide dimensions (meters), a = broad wall, b = narrow wall
% m_max,n_max : max mode indices to include
% er,mur : relative permittivity/permeability (default 1)
%
% Returns table with columns: Type, m, n, fc_Hz

if nargin < 5 || isempty(er), er = 1; end
if nargin < 6 || isempty(mur), mur = 1; end

c0 = 299792458;   % m/s
c = c0 / sqrt(er*mur);

rows = {};
for m = 0:m_max
  for n = 0:n_max
    if m==0 && n==0
        continue; % not a valid mode
    end

    kc = sqrt((m*pi/a)^2 + (n*pi/b)^2);
    fc = (c/(2*pi)) * kc; % = (c/2)*sqrt((m/a)^2+(n/b)^2)

    % TE modes: allowed for (m,n) not both zero (already handled)
    rows(end+1,:) = {"TE", m, n, fc};


    % TM modes: require m>0 AND n>0
    if (m > 0) && (n > 0)
        rows(end+1, :) = {"TM", m, n, fc}; % ok <AGROW>
    end
  end
end

% Convert rows into proper arrays first
Type = string(rows(:,1));
m_vals = cell2mat(rows(:,2));
n_vals = cell2mat(rows(:,3));
fc_vals = cell2mat(rows(:,4));

% Create table cleanly
T = table(Type, m_vals, n_vals, fc_vals, ...
    'VariableNames', {'Type','m','n','fc_Hz'});

% Sort by cutoff
T = sortrows(T, 'fc_Hz', 'ascend');
end
