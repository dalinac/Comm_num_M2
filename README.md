# Communication numérique 2 - Master 2 ELISE

Dalina CHABANE - Abderraouf MESSAOUDI

| Dossier | Contenu |
|---|---|
| `CM/` | Supports de cours (PDF) et notes annotées (Xournal++) |
| `Dropoff_python_CM1_CD/` | Codes Python du CM1 (codage de source) |
| `TP1/` | Ressources du TP1 |
| `LAB_2/` | Ressources du LAB 2 |
| `LAB_3_Codage_de_canal/` | TP codage de canal (MATLAB) |
| `TDAO1_CM1_MPEG/` | TDAO1 du chapitre 1 (codage audio MPEG) : sujet et codes rendus |

## LAB 3 - Codage de canal

Scripts à lancer dans MATLAB depuis le dossier `LAB_3_Codage_de_canal/` :

- `TP3_partie_i.m` : Phase I, bit de parité et effet du canal ;
- `TP3_partie_ii.m` : Phase II, code de Hamming (7,4) et correction par syndrome ;
- `TP3_partie_ii_viterbi.m` : Phase II, codes convolutifs et décodage de Viterbi.

Fonctions fournies par l'enseignant : `mywavegen.m`, `myCanal.m`, `myMatch.m`,
`myBinary.m`, `myeyediag.m`, `mywaveplot.m` (ligne `axis('state')` remplacée pour
les versions récentes de MATLAB), `partie_ii_2.m`, `TP2_partie-ii.m`.

`myCanal.m` utilise `cheby1` (Signal Processing Toolbox).
