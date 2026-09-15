# Huffman
# Exercice : BACFGABDDACEACG

from collections import Counter


class Noeud:
    def __init__(self, poids, symbole=None, g=None, d=None):
        self.poids = poids
        self.symbole = symbole
        self.g = g
        self.d = d

    def feuille(self):
        return self.symbole is not None


def construire(occ):
    noeuds = [Noeud(w, s) for s, w in occ.items()]
    noeuds.sort(key=lambda n: (-n.poids, n.symbole))

    while len(noeuds) > 1:
        d = noeuds.pop()
        g = noeuds.pop()
        f = Noeud(g.poids + d.poids, None, g, d)
        # on remet le noeud fusionne a sa place dans la liste triee
        p = len(noeuds)
        while p > 0 and noeuds[p - 1].poids < f.poids:
            p -= 1
        noeuds.insert(p, f)
    return noeuds[0]


def codes_de(racine):
    codes = {}

    def parcours(n, prefixe):
        if n.feuille():
            codes[n.symbole] = prefixe
        else:
            parcours(n.g, prefixe + "0")
            parcours(n.d, prefixe + "1")

    parcours(racine, "")
    return codes


def encode(txt, codes):
    return "".join(codes[c] for c in txt)


def decode(bits, racine):
    res, n = "", racine
    for b in bits:
        n = n.g if b == "0" else n.d
        if n.feuille():
            res += n.symbole
            n = racine
    return res


if __name__ == "__main__":
    MSG = "BACFGABDDACEACG"
    occ = Counter(MSG)
    tri = sorted(occ.items(), key=lambda x: (-x[1], x[0]))

    print("chaine :", MSG)
    print("\nsymboles :", sorted(occ))

    print("\ntable des frequences")
    for s, k in tri:
        print("   %s : %d   p = %d/%d" % (s, k, k, len(MSG)))

    racine = construire(occ)
    codes = codes_de(racine)

    print("\ncodes binaires")
    for s, k in tri:
        print("   %s -> %-5s" % (s, codes[s]))

    bits = encode(MSG, codes)
    print("\ntaille compressee :", len(bits), "bits (original :", 8 * len(MSG), "bits)")

