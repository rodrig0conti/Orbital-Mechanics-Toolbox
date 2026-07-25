function tests = test_toolbox
% test_toolbox - unit test per le funzioni del toolbox di meccanica orbitale
% per lanciarli: runtests('test_toolbox')
% ogni funzione local che inizia con "test..." e' un caso di prova.
tests = functiontests(localfunctions);
end


function test_kep2eci_orbita_circolare_equatoriale(testCase)
% orbita circolare equatoriale al pericentro: ECI e perifocale coincidono.
% il satellite deve stare a 7000 km sull'asse x, velocita' su +y.
mu = 398600;
a = 7000;
[r, v] = keplerian_to_eci_parameters(a, 0, 0, 0, 0, 0);

r_atteso = [a; 0; 0];
v_atteso = [0; sqrt(mu/a); 0];

verifyEqual(testCase, r, r_atteso, 'AbsTol', 1e-9);
verifyEqual(testCase, v, v_atteso, 'AbsTol', 1e-9);
end


function test_kep2eci_omega_ruota_in_ECI(testCase)
% con omega = 90 gradi la posizione deve ruotare nel piano inerziale:
% da [7000;0;0] a [0;7000;0]. questo conferma che l'output e' in ECI.
mu = 398600;
a = 7000;
[r, v] = keplerian_to_eci_parameters(a, 0, 0, 0, pi/2, 0);

r_atteso = [0; a; 0];
v_atteso = [-sqrt(mu/a); 0; 0];

verifyEqual(testCase, r, r_atteso, 'AbsTol', 1e-9);
verifyEqual(testCase, v, v_atteso, 'AbsTol', 1e-9);
end


function test_kep2eci_modulo_raggio(testCase)
% controllo indipendente dagli angoli: per un'orbita ellittica al pericentro
% il modulo del raggio deve essere a*(1-e), qualunque siano gli angoli.
a = 10000;
e = 0.2;
[r, ~] = keplerian_to_eci_parameters(a, e, 0.3, 1.0, 0.5, 0);

r_pericentro = a*(1-e);
verifyEqual(testCase, norm(r), r_pericentro, 'AbsTol', 1e-6);
end

function test_roundtrip_kep_eci_kep(testCase)
% round-trip: elementi -> ECI -> elementi deve restituire gli stessi
% elementi di partenza. verifica entrambe le conversioni in un colpo solo.
% uso un'orbita "generica" (inclinata, eccentrica, angoli non nulli) per
% evitare i casi degeneri dove gli angoli non sono definiti.
a0 = 12000; e0 = 0.2; i0 = 0.5; Om0 = 1.0; om0 = 0.7; th0 = 1.2;

[r, v] = keplerian_to_eci_parameters(a0, e0, i0, Om0, om0, th0);
[a1,e1,i1,Om1,om1,th1] = perifocal_to_keplerian_parameters(r(1),r(2),r(3),v(1),v(2),v(3));

verifyEqual(testCase, a1,  a0,  'RelTol', 1e-9);
verifyEqual(testCase, e1,  e0,  'AbsTol', 1e-9);
verifyEqual(testCase, i1,  i0,  'AbsTol', 1e-9);
verifyEqual(testCase, Om1, Om0, 'AbsTol', 1e-9);
verifyEqual(testCase, om1, om0, 'AbsTol', 1e-9);
verifyEqual(testCase, th1, th0, 'AbsTol', 1e-9);
end


function test_eci2kep_semiasse_da_vettore_stato(testCase)
% controllo diretto della inversa: dato un vettore di stato noto,
% il semiasse deve venire dall'energia specifica. orbita circolare a 7000 km.
mu = 398600;
a_atteso = 7000;
v_circ = sqrt(mu/a_atteso);
[a,e,i] = perifocal_to_keplerian_parameters(7000,0,0, 0,v_circ,0);

verifyEqual(testCase, a, a_atteso, 'AbsTol', 1e-6);
verifyEqual(testCase, e, 0, 'AbsTol', 1e-9);   % circolare
verifyEqual(testCase, i, 0, 'AbsTol', 1e-9);   % equatoriale
end

function test_tof_mezza_orbita_pericentro_apocentro(testCase)
% dal pericentro (th=0) all'apocentro (th=pi) il tempo di volo deve essere
% esattamente meta' periodo, indipendentemente dall'eccentricita'.
% e' un caso analitico esatto: buon controllo per TOF.
mu = 398600;
a = 10000;
e = 0.3;

t = TOF(a, e, 0, pi, mu);
t_atteso = pi*sqrt(a^3/mu);   % mezzo periodo

verifyEqual(testCase, t, t_atteso, 'RelTol', 1e-9);
end


function test_tof_indipendente_da_e_su_mezza_orbita(testCase)
% controllo aggiuntivo: il tempo pericentro->apocentro e' mezzo periodo
% per QUALSIASI eccentricita'. provo con e diverse e verifico che il
% risultato non dipenda da e (proprieta' di simmetria dell'ellisse).
mu = 398600;
a = 8000;
t_atteso = pi*sqrt(a^3/mu);

for e = [0.0, 0.1, 0.5, 0.8]
    t = TOF(a, e, 0, pi, mu);
    verifyEqual(testCase, t, t_atteso, 'RelTol', 1e-9);
end
end