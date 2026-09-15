# Shannon-Fano
# Exercice : ACBBCDECECBCEEECCCCABCECBDBDBD

from collections import Counter

BIT_HAUT = "0"   


def coupure(poids):
    # on cherche l'endroit ou les deux cumuls sont les plus proches
    total = sum(poids)
    best, ecart_min, cumul = 1, None, 0
    for k in range(1, len(poids)):
        cumul += poids[k - 1]
        ecart = abs(cumul - (total - cumul))
        if ecart_min is None or ecart < ecart_min:
            best, ecart_min = k, ecart
    return best


def shannon_fano(occ):
    items = sorted(occ.items(), key=lambda x: (-x[1], x[0]))
    codes = {s: "" for s in occ}
    bit_bas = "1" if BIT_HAUT == "0" else "0"

    def diviser(groupe):
        if len(groupe) <= 1:
            return
        k = coupure([w for _, w in groupe])
        haut, bas = groupe[:k], groupe[k:]
        print("   %s = %d -> %s   |   %s = %d -> %s" % (
            "".join(s for s, _ in haut), sum(w for _, w in haut), BIT_HAUT,
            "".join(s for s, _ in bas), sum(w for _, w in bas), bit_bas))
        for s, _ in haut:
            codes[s] += BIT_HAUT
        for s, _ in bas:
            codes[s] += bit_bas
        diviser(haut)
        diviser(bas)

    diviser(items)
    return codes


def encode(txt, codes):
    return "".join(codes[c] for c in txt)


def decode(bits, codes):
    inverse = {v: k for k, v in codes.items()}
    res, buf = "", ""
    for b in bits:
        buf += b
        if buf in inverse:
            res += inverse[buf]
            buf = ""
    return res


if __name__ == "__main__":
    MSG = "ACBBCDECECBCEEECCCCABCECBDBDBD"
    occ = Counter(MSG)
    tri = sorted(occ.items(), key=lambda x: (-x[1], x[0]))

    print("chaine :", MSG)
    print("\nsymboles utilises :", sorted(occ))
    for s, k in tri:
        print("   %s : %2d   p = %.4f" % (s, k, k / len(MSG)))

    print("\ntable de division")
    codes = shannon_fano(occ)

    print("\ncodes binaires")
    for s, k in tri:
        print("   %s -> %-4s" % (s, codes[s]))

    bits = encode(MSG, codes)
    print("\ntaille compressee :", len(bits), "bits (original :", 8 * len(MSG), "bits)")
