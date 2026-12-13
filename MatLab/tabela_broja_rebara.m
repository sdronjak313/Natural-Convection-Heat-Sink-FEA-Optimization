%% Domaći zadatak 2 - slučaj B (Indeks: 2018/2025, Stefan Dronjak)
% Ručni proračun i prvi izbor dimenzija (Poglavlje 4: koraci 4.1 - 4.5)
clear; clc; close all;

%% 1. Ulazni podaci za indeks 2018/2025 (K = 20185)
W    = 0.150;       % sirina osnove [m] (150 mm)
L    = 0.340;       % visina osnove = duzina rebra [m] (340 mm)
tf   = 0.002;       % debljina rebra [m] (2.0 mm)
Ta   = 35.0;        % temperatura okolnog vazduha [°C]
Pd   = 65.0;        % snaga gubitaka [W]
nm   = 2;           % broj modula
Am   = 0.060*0.050; % povrsina otiska jednog modula [m^2]
q    = Pd/(nm*Am);  % toplotni fluks na otisku [W/m^2]
k_al = 210.0;       % toplotna provodnost EN AW-6060 T6 [W/(m*K)]
f0   = 140.0;       % granica tecenja [MPa]
Tdop = 80.0;        % dozvoljena temperatura [°C]
T0   = 20.0;        % temperatura montaze [°C]
g    = 9.81;        % ubrzanje Zemljine teze [m/s^2]
rho  = 2700.0;      % gustina aluminijuma [kg/m^3]

%% 2. Korak 4.1: Iterativni proracun za prvi izbor (tb = 4 mm, Hf = 60 mm, N = 10)
tb_init = 0.004;    % 4 mm
Hf_init = 0.060;    % 60 mm
N_init  = 10;       % broj rebara

[Tb_41, h_41, m_41, etaf_41, s_41, mass_41, hist] = ...
    resi_hladnjak(W, L, tb_init, Hf_init, N_init, tf, Ta, Pd, k_al, g, rho);

fprintf('=== KORAK 4.1: PRVI IZBOR (tb = 4 mm, Hf = 60 mm, N = 10) ===\n');
fprintf('s = %.2f mm, Hf/s = %.2f\n', s_41*1000, Hf_init/s_41);
fprintf('%-6s %-8s %-8s %-8s %-8s %-8s %-8s %-8s\n', ...
    'Korak', 'Tb[C]', 'Tf[C]', 'Ra_s', 'El', 'Nu_s', 'h', 'nova_Tb');
for idx = 1:size(hist, 1)
    fprintf('%-6d %-8.2f %-8.2f %-8.0f %-8.1f %-8.3f %-8.3f %-8.2f\n', ...
        hist(idx,1), hist(idx,2), hist(idx,3), hist(idx,4), ...
        hist(idx,5), hist(idx,6), hist(idx,7), hist(idx,8));
end
fprintf('Konacno: h = %.2f W/(m^2*K), m = %.2f m^-1, eta_f = %.3f, Tb = %.1f C, masa = %.2f kg\n\n', ...
    h_41, m_41, etaf_41, Tb_41, mass_41);

%% 3. Korak 4.2: Zavisnost Tb(N) za Hf = 30, 45 i 60 mm i generisanje grafika
N_vec  = 6:16;
Hf_vec = [0.030, 0.045, 0.060];
Tb_mat = zeros(length(Hf_vec), length(N_vec));

for i = 1:length(Hf_vec)
    for j = 1:length(N_vec)
        Tb_mat(i, j) = resi_hladnjak(W, L, tb_init, Hf_vec(i), N_vec(j), tf, Ta, Pd, k_al, g, rho);
    end
end

% Granicni broj rebara za konstruktivni uslov s >= 13 mm (podloska M6 precnika 12 mm)
s_min  = 0.013; % 13 mm
N_lim  = (W + s_min) / (tf + s_min); % = (0.150 + 0.013)/(0.002 + 0.013) = 10.87 -> N <= 10

figure('Color', 'w', 'Position', [150, 150, 680, 440]);
hold on; grid on; box on;

% Tri krive za Hf = 30, 45 i 60 mm
p1 = plot(N_vec, Tb_mat(1,:), '-o', 'Color', [0.08 0.16 0.36], 'MarkerFaceColor', [0.08 0.16 0.36], 'LineWidth', 1.3, 'MarkerSize', 5.5);
p2 = plot(N_vec, Tb_mat(2,:), '-s', 'Color', [0.78 0.32 0.08], 'MarkerFaceColor', [0.78 0.32 0.08], 'LineWidth', 1.3, 'MarkerSize', 5.5);
p3 = plot(N_vec, Tb_mat(3,:), '-^', 'Color', [0.10 0.48 0.20], 'MarkerFaceColor', [0.10 0.48 0.20], 'LineWidth', 1.3, 'MarkerSize', 5.5);

% Horizontalne referentne linije: T_dop = 80 C i cilj 70 C
yline(80, '--', 'Color', [0.75 0.10 0.10], 'LineWidth', 1.3);
yline(70, ':',  'Color', [0.40 0.40 0.40], 'LineWidth', 1.2);

% Vertikalna linija konstruktivnog ogranicenja s = 13 mm
xline(N_lim, '-', 'Color', [0.45 0.45 0.45], 'LineWidth', 1.2);
text(N_lim - 0.15, 102, 's = 13 mm', 'HorizontalAlignment', 'right', ...
    'Color', [0.40 0.40 0.40], 'FontSize', 10);

xlabel('broj rebara N', 'FontSize', 11);
ylabel('T_b [°C]', 'FontSize', 11);
xlim([6 16]);
ylim([58 106]);
xticks(6:2:16);
yticks(60:10:100);

legend([p1, p2, p3], {'H_f = 30', 'H_f = 45', 'H_f = 60'}, ...
    'Location', 'northeast', 'FontSize', 10);

set(gca, 'FontSize', 10.5, 'LineWidth', 0.9);

%% 4. Koraci 4.3, 4.4 i 4.5: Sirenje toplote, dilatacija, napon, vijak i ovalne rupe
% 4.3 Sirenje toplote
udeo_modula = (nm * Am) / (W * L) * 100;
dT_deblj    = q * tb_init / k_al;
h_eff       = Pd / ((Tb_41 - Ta) * W * L);
duzina_mb   = sqrt(k_al * tb_init / h_eff) * 1000; % [mm]
masa_1mm    = rho * W * L * 0.001;                 % [kg]

% 4.4 Termicka dilatacija, napon i sila u vijku
E       = 70000;   % [MPa]
nu_p    = 0.33;
alpha   = 23e-6;   % [1/K]
gamma_Q = 1.5;
gamma_M1= 1.10;
Fv_Rd   = 7718;    % [N]

dT_rad  = Tb_41 - T0;
Lv      = (L * 1000) - 2 * 15; % [mm] = 310 mm
delta   = alpha * dT_rad * Lv; % [mm]
sigma_Ed= gamma_Q * (E * alpha * dT_rad / (1 - nu_p)); % [MPa]
A_half  = (W*1000)*(tb_init*1000)/2 + (N_init/2)*(Hf_init*1000)*(tf*1000); % [mm^2]
Fv_Ed   = gamma_Q * (E * alpha * dT_rad * A_half) / 3; % [N]

% 4.5 Ovalne rupe i ivicna rastojanja
x_left  = tf*1000 + (s_41*1000)/2; % 9.22 mm
x_right = W*1000 - x_left;         % 140.78 mm
L_max   = sqrt((x_right - x_left)^2 + (325 - 170)^2); % [mm]
delta_max = alpha * dT_rad * L_max; % [mm]

fprintf('=== KORAK 4.3: SIRENJE TOPLOTE ===\n');
fprintf('Udeo povrsine modula: %.1f %%, dT_deblj = %.2f K\n', udeo_modula, dT_deblj);
fprintf('h_eff = %.1f W/(m^2*K), 1/m_b = %.0f mm (W/2 = %.0f mm), +1 mm = %.2f kg\n\n', ...
    h_eff, duzina_mb, W*500, masa_1mm);

fprintf('=== KORAK 4.4: TERMICKE DILATACIJE I NAPON ===\n');
fprintf('dT = %.1f K, Lv = %.0f mm -> delta = %.2f mm\n', dT_rad, Lv, delta);
fprintf('sigma_Ed = %.0f MPa (> %.1f MPa), A_1/2 = %.0f mm^2 -> Fv_Ed = %.0f kN (>> %.2f kN)\n\n', ...
    sigma_Ed, f0/gamma_M1, A_half, Fv_Ed/1000, Fv_Rd/1000);

fprintf('=== KORAK 4.5: OVALNE RUPE ===\n');
fprintf('x = %.2f mm i %.2f mm, e = %.2f mm (>= 7.92 mm)\n', x_left, x_right, x_left);
fprintf('L_max = %.1f mm -> delta_max = %.2f mm (ovalna rupa 6.6 x 9 mm daje +/- 1.2 mm hoda)\n', ...
    L_max, delta_max);

%% Lokalna funkcija za iterativni proracun hladnjaka
function [Tb_kon, h_kon, m_kon, etaf_kon, s, masa, hist] = ...
    resi_hladnjak(W, L, tb, Hf, N, tf, Ta, Pd, k_al, g, rho)

    s  = (W - N * tf) / (N - 1);
    Af = 2 * N * Hf * L + N * tf * L;
    Ab = (W - N * tf) * L;

    Tb   = Ta + 20.0;
    hist = [];

    for korak = 1:30
        Tf   = 0.5 * (Tb + Ta);
        beta = 1.0 / (Tf + 273.15);
        nu   = 1.33e-5 + 9e-8 * Tf;
        a    = nu / 0.71;
        ka   = 0.0241 + 7.7e-5 * Tf;

        Ra   = g * beta * (Tb - Ta) * (s^3) / (nu * a);
        El   = Ra * s / L;
        Nu   = (576.0 / (El^2) + 2.873 / sqrt(El))^(-0.5);
        h    = Nu * ka / s;

        m    = sqrt(2 * h / (k_al * tf));
        etaf = tanh(m * Hf) / (m * Hf);

        Tb_nova = Ta + Pd / (h * (Ab + etaf * Af));
        hist = [hist; korak, Tb, Tf, Ra, El, Nu, h, Tb_nova]; %#ok<AGROW>

        if abs(Tb_nova - Tb) < 1e-4
            break;
        end
        Tb = 0.5 * (Tb + Tb_nova);
    end

    Tb_kon   = Tb_nova;
    h_kon    = h;
    m_kon    = m;
    etaf_kon = etaf;
    masa     = rho * (W * L * tb + N * Hf * tf * L);
end