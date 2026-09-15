# RLE - Run Length Encoding
# Communication numerique, codage de source

def decoupe_runs(data):
    runs = []
    courant, n = data[0], 1
    for s in data[1:]:
        if s == courant:
            n += 1
        else:
            runs.append((n, courant))
            courant, n = s, 1
    runs.append((n, courant))
    return runs


def encode_binaire(data):
    return [(n, s) for n, s in decoupe_runs(data)]


def decode_binaire(runs):
    return "".join(s * n for n, s in runs)


def encode_texte(txt):
    res = ""
    for n, c in decoupe_runs(txt):
        # on ne compresse que si ca vaut le coup
        if n >= 2:
            res += str(n) + c
        else:
            res += c
    return res


def decode_texte(code):
    res = ""
    i = 0
    while i < len(code):
        if code[i].isdigit():
            j = i
            while code[j].isdigit():
                j += 1
            res += code[j] * int(code[i:j])
            i = j + 1
        else:
            res += code[i]
            i += 1
    return res


# variante motif : le # du cours est ambigu quand les donnees sont des
# chiffres, on delimite donc avec #compte*motif#
def encode_motif(txt, mini=3):
    res = ""
    i = 0
    while i < len(txt):
        meilleur = None
        for taille in range(1, 5):
            motif = txt[i:i + taille]
            if len(motif) < taille:
                break
            n = 1
            while txt[i + n * taille:i + (n + 1) * taille] == motif:
                n += 1
            if n >= mini and (meilleur is None or n * taille > meilleur[1] * len(meilleur[0])):
                meilleur = (motif, n)
        if meilleur:
            motif, n = meilleur
            res += "#%d*%s#" % (n, motif)
            i += n * len(motif)
        else:
            res += txt[i]
            i += 1
    return res


def decode_motif(code):
    res = ""
    i = 0
    while i < len(code):
        if code[i] == "#":
            etoile = code.index("*", i)
            fin = code.index("#", etoile)
            res += code[etoile + 1:fin] * int(code[i + 1:etoile])
            i = fin + 1
        else:
            res += code[i]
            i += 1
    return res


if __name__ == "__main__":
    b = "11111111000001111110000"
    runs = encode_binaire(b)
    print("binaire :", b)
    print("code    :", " ".join(str(n) + s for n, s in runs), "(attendu 81 50 61 40)")
    print("decode  :", decode_binaire(runs))

    print()
    for mot in ["Elle", "donnée", "aaaabbbcd"]:
        c = encode_texte(mot)
        print("%-10s -> %-10s -> %s" % (mot, c, decode_texte(c)))

    print()
    s = "88888888" + "24242424242424" + "67676767"
    c = encode_motif(s)
    print("motifs  :", s)
    print("code    :", c)
    print("decode  :", decode_motif(c))

    # sur du texte normal ca ne sert a rien, RLE est fait pour les images
    t = "la communication numerique"
    print()
    print("texte   :", t, "->", encode_texte(t), "(aucun gain)")
