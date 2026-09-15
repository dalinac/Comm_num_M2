# MTF - Move To Front
# Communication numerique, codage de source

import string

ALPHABET = list(string.ascii_uppercase)


def encode(txt, detail=False):
    table = list(ALPHABET)
    sortie = []
    for c in txt:
        i = table.index(c)
        sortie.append(i)
        table.pop(i)
        table.insert(0, c)   # on remonte le symbole en tete
        if detail:
            print("   %s -> %2d   table : %s..." % (c, i, "".join(table[:8])))
    return sortie


def decode(indices):
    table = list(ALPHABET)
    res = ""
    for i in indices:
        c = table[i]
        res += c
        table.pop(i)
        table.insert(0, c)
    return res


if __name__ == "__main__":
    src = "EEEEEABBB"
    print("source :", src)
    idx = encode(src, detail=True)
    print("code   :", "".join(map(str, idx)), "(attendu 400001200)")
    print("decode :", decode(idx))
