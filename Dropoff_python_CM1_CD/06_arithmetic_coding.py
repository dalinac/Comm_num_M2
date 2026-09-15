# Codage arithmetique
# exactement les valeurs du cours

from fractions import Fraction
from collections import Counter, OrderedDict


def modele(msg):
    occ = Counter(msg)
    n = len(msg)
    # comme dans la table du cours : lettres d'abord, apostrophe a la fin
    ordre = sorted(occ, key=lambda c: (not c.isalpha(), c))

    table, borne = OrderedDict(), Fraction(0)
    for s in ordre:
        largeur = Fraction(occ[s], n)
        table[s] = (borne, borne + largeur)
        borne += largeur
    return table, occ


def encode(msg, table, detail=False):
    inf, sup = Fraction(0), Fraction(1)
    if detail:
        print("   %-4s %.12f   %.12f" % ("-", float(inf), float(sup)))
    for c in msg:
        b_inf, b_sup = table[c]
        largeur = sup - inf
        inf, sup = inf + largeur * b_inf, inf + largeur * b_sup
        if detail:
            print("   %-4r %.12f   %.12f" % (c, float(inf), float(sup)))
    return inf, sup


def decode(code, table, longueur):
    res = ""
    for _ in range(longueur):
        for s, (inf, sup) in table.items():
            if inf <= code < sup:
                res += s
                code = (code - inf) / (sup - inf)
                break
    return res


if __name__ == "__main__":
    MSG = "l'encodage"
    table, occ = modele(MSG)

    print("message :", MSG)
    print("\ntable des probabilites")
    for s, (inf, sup) in table.items():
        print("   %-3r %d/%d   [%.4f , %.4f]" % (s, occ[s], len(MSG),
                                                 float(inf), float(sup)))

    print("\ncodage")
    inf, sup = encode(MSG, table, detail=True)
    print("\ncode = %.10f  (attendu 0.6944364106)" % float(inf))

    print("decodage :", repr(decode(inf, table, len(MSG))))
