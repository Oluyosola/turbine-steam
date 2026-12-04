# Literature shortlist

Written for: you, starting the literature review. Import `shortlist.ris` into EndNote (File → Import → File, import option "Reference Manager (RIS)"). Each record's Notes field says what it should support.

Every DOI and link below was checked by web search on 2026-12-04. Two records lack a verified DOI and say so in their notes.

## Read first (they back the thresholds marked L or S)

| # | Reference | Supports (dictionary) |
|---|---|---|
| 1 | ISO 20816-3:2022 — [iso.org](https://www.iso.org/standard/78311.html) | V_rms zones 2.3 / 4.5 / 7.1 mm/s (§4.1, S) |
| 2 | API Std 612, 8th ed. (2020) — [GlobalSpec](https://standards.globalspec.com/std/369632/api-std-612) | trip speed ≥ 110 % (§4.1, §4.4, S) |
| 3 | ASME TDP-1-2023 — [asme.org](https://www.asme.org/codes-standards/find-codes-standards/prevention-of-water-damage-to-steam-turbines-used-for-electric-power-generation-fossil-fueled-plants) | ΔT_case, drains, F_D (§4.1, L) |
| 4 | ASTM D4378-24 — [astm.org](https://store.astm.org/d4378-24.html) | water in oil 100 / 200 ppm (§4.1, L) |
| 5 | Wagner et al. (2000), IAPWS-IF97 — [doi:10.1115/1.483186](https://doi.org/10.1115/1.483186) | steam tables, design-point check (§5.10) |
| 6 | Beebe (2003) — [doi:10.1108/13552510310482361](https://doi.org/10.1108/13552510310482361) | Δη_t and r_P1 for deposits (§4.1, L) |
| 7 | Cooke (1985), Stodola's ellipse — [doi:10.1115/1.3239778](https://doi.org/10.1115/1.3239778) | P_1 ∝ flow (§4.2, §4.5, L) |
| 8 | Muszynska (1986), whirl and whip — [NTRS](https://ntrs.nasa.gov/citations/19860020701) | sub-synchronous whirl 0.42–0.48X (§4.9) |

## Reasoning methods (methodology chapter)

| # | Reference | Use |
|---|---|---|
| 9 | Reiter (1987) — [doi:10.1016/0004-3702(87)90062-2](https://doi.org/10.1016/0004-3702(87)90062-2) | consistency-based diagnosis, hitting sets |
| 10 | de Kleer & Williams (1987) — [doi:10.1016/0004-3702(87)90063-4](https://doi.org/10.1016/0004-3702(87)90063-4) | multiple faults, conflicts |
| 11 | Peng & Reggia (1990) — [doi:10.1007/978-1-4419-8682-5](https://doi.org/10.1007/978-1-4419-8682-5) | parsimonious covering; explains the Test C result |
| 12 | Reiter (1980) — [doi:10.1016/0004-3702(80)90014-4](https://doi.org/10.1016/0004-3702(80)90014-4) | default logic |
| 13 | Poole (1988) — [doi:10.1016/0004-3702(88)90077-X](https://doi.org/10.1016/0004-3702(88)90077-X) | defaults as assumptions |
| 14 | Clark (1978) — [doi:10.1007/978-1-4684-3384-5_11](https://doi.org/10.1007/978-1-4684-3384-5_11) | negation as failure, missing ≠ false |
| 15 | Buchanan & Shortliffe (1984), MYCIN — [free chapters](https://people.dbmi.columbia.edu/~ehs7001/Buchanan-Shortliffe-1984/MYCIN%20Book.htm) | explanation facility; certainty factors versus probabilities |
| 16 | Sterling & Shapiro (1994), The Art of Prolog — [MIT Press](https://mitpressbookstore.mit.edu/book/9780262691635) | meta-interpreters, cuts |

## Fault diagnosis background and related work

| # | Reference | Use |
|---|---|---|
| 17 | Venkatasubramanian et al. (2003), Part I — [doi:10.1016/S0098-1354(02)00160-6](https://doi.org/10.1016/S0098-1354(02)00160-6) | taxonomy of FDD methods (also read Parts II and III) |
| 18 | Isermann (2006) — [doi:10.1007/3-540-30368-5](https://doi.org/10.1007/3-540-30368-5) | residuals, analytical redundancy, sensor faults |
| 19 | IEC 60534-2-1:2011 — [iec.ch](https://webstore.iec.ch/en/publication/2461) | limit of the eq. 13 proxy |
| 20 | Kirk & Guo (2003) — [PDF](https://vtechworks.lib.vt.edu/bitstream/10919/79100/2/IJRM.2003.146163.pdf) | rule-based vibration expert system |
| 21 | Song et al. (2009) — [doi:10.4028/www.scientific.net/KEM.413-414.539](https://doi.org/10.4028/www.scientific.net/KEM.413-414.539) | rule-based steam-turbine diagnosis |
| 22 | Aronson et al. — [doi:10.2495/EQ-V5-N1-70-81](https://www.iieta.org/journals/ijepm/paper/10.2495/EQ-V5-N1-70-81) | Bayes-based steam-turbine expert system (contrast) |
| 23 | ISO 10437:1993 — [iso.org](https://www.iso.org/standard/18499.html) | ISO counterpart of API 612; check its status |

## Gaps still open

- **Bearing metal temperature 105 / 115 °C (§4.1, T_b).** No citable source verified yet. Open sources the search found place babbitt softening at about 125–135 °C, and they quote alarm and trip practice in °F that differs from ours. Look in the Texas A&M Turbomachinery Symposium tutorials and in the OEM manual for the reference machine. Until then, T_b stays status A in the report.
- **P_o 1.0 / 0.7 bar(g), T_l,in and ΔT_l limits, condenser pressure limits.** Assumption (A) until an OEM manual or API 614 (lube-oil systems, not yet checked) backs them.
- Reiter's 1987 HS-tree has a known correction (Greiner, Smith and Wilkerson, 1989). Add it if the report describes the HS-tree. The implementation here enumerates bounded subsets, so it does not depend on it.
