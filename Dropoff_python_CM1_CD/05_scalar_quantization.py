# Quantification scalaire
# image 128x128 en niveaux de gris, n = 8 bits

from collections import Counter

import numpy as np

N_BITS = 8
TAILLE = 128


def huffman(occ):
    noeuds = [(w, s, None, None) for s, w in occ.items()]
    noeuds.sort(key=lambda x: (-x[0], x[1]))
    while len(noeuds) > 1:
        d, g = noeuds.pop(), noeuds.pop()
        f = (g[0] + d[0], None, g, d)
        p = len(noeuds)
        while p > 0 and noeuds[p - 1][0] < f[0]:
            p -= 1
        noeuds.insert(p, f)
    codes = {}

    def parcours(n, prefixe):
        if n[1] is not None:
            codes[n[1]] = prefixe
        else:
            parcours(n[2], prefixe + "0")
            parcours(n[3], prefixe + "1")

    parcours(noeuds[0], "")
    return codes


def image_test(taille=TAILLE):
    # image synthetique : ciel en degrade, bande sombre, sol clair,
    # silhouette, plus un peu de bruit
    rng = np.random.default_rng(0)
    y, x = np.mgrid[0:taille, 0:taille]
    img = 60 + 40 * (y / taille)
    img[y < taille // 3] = 90
    img[y > 2 * taille // 3] = 200
    img[(abs(x - taille // 2) < 6) & (y > taille // 2) & (y < 5 * taille // 6)] = 25
    img += rng.normal(0, 3, img.shape)
    return np.clip(img, 0, 255).astype(np.uint8)


# cas 1 : on compte les niveaux presents et on code a longueur variable
def compression_entropique(img):
    occ = Counter(img.ravel().tolist())
    codes = huffman(occ)
    bits = sum(len(codes[n]) * k for n, k in occ.items())
    return codes, bits


# cas 2 : on force m bits, donc 2^n niveaux -> 2^m classes
def quantification(img, m):
    pas = 2 ** N_BITS / 2 ** m
    indices = np.minimum((img / pas).astype(np.uint16), 2 ** m - 1)
    # dictionnaire de correspondance code <-> niveau
    dico = {k: int(min(255, round((k + 0.5) * pas))) for k in range(2 ** m)}
    table = np.array([dico[k] for k in range(2 ** m)], dtype=np.uint8)
    return indices, dico, table[indices]


if __name__ == "__main__":
    img = image_test()
    bits_bruts = img.size * N_BITS

    print("image %dx%d, %d bits/pixel" % (TAILLE, TAILLE, N_BITS))
    print("   pixels           :", img.size)
    print("   taille brute     :", bits_bruts, "bits")
    print("   niveaux presents :", len(np.unique(img)), "/ 256")

    print("\ncas 1 : compression entropique (sans perte)")
    codes, bits = compression_entropique(img)
    print("   niveaux comptes :", len(codes))
    print("   taille          : %d bits (%.4f bits/pixel)" % (bits, bits / img.size))

    print("\ncas 2 : compression perceptuelle (avec perte)")
    print("   m   classes   bits")
    for m in [6, 4, 3, 2]:
        indices, dico, reconstruite = quantification(img, m)
        print("   %d   %4d    %7d" % (m, 2 ** m, img.size * m))
