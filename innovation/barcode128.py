# Name: Musana Jean Bosco | Student ID: 27133 | Group: C | Project: WorkforceTrack
"""barcode128.py: draws a Code 128 (subset B) barcode as SVG, no extra library needed.
The employee badge carries the employee id; a barcode scanner (it acts like a keyboard) types the id into the scan page.
How Code 128 works: every symbol is 3 bars and 3 spaces that fill 11 modules (the stop symbol has 13).
The list below gives the widths of bar, space, bar, space, bar, space for each symbol value 0-106.
Check symbol = (start value + sum of position x symbol value) mod 103."""

START_B, STOP = 104, 106

WIDTHS = {
    0: "212222",
    1: "222122",
    2: "222221",
    3: "121223",
    4: "121322",
    5: "131222",
    6: "122213",
    7: "122312",
    8: "132212",
    9: "221213",
    10: "221312",
    11: "231212",
    12: "112232",
    13: "122132",
    14: "122231",
    15: "113222",
    16: "123122",
    17: "123221",
    18: "223211",
    19: "221132",
    20: "221231",
    21: "213212",
    22: "223112",
    23: "312131",
    24: "311222",
    25: "321122",
    26: "321221",
    27: "312212",
    28: "322112",
    29: "322211",
    30: "212123",
    31: "212321",
    32: "232121",
    33: "111323",
    34: "131123",
    35: "131321",
    36: "112313",
    37: "132113",
    38: "132311",
    39: "211313",
    40: "231113",
    41: "231311",
    42: "112133",
    43: "112331",
    44: "132131",
    45: "113123",
    46: "113321",
    47: "133121",
    48: "313121",
    49: "211331",
    50: "231131",
    51: "213113",
    52: "213311",
    53: "213131",
    54: "311123",
    55: "311321",
    56: "331121",
    57: "312113",
    58: "312311",
    59: "332111",
    60: "314111",
    61: "221411",
    62: "431111",
    63: "111224",
    64: "111422",
    65: "121124",
    66: "121421",
    67: "141122",
    68: "141221",
    69: "112214",
    70: "112412",
    71: "122114",
    72: "122411",
    73: "142112",
    74: "142211",
    75: "241211",
    76: "221114",
    77: "413111",
    78: "241112",
    79: "134111",
    80: "111242",
    81: "121142",
    82: "121241",
    83: "114212",
    84: "124112",
    85: "124211",
    86: "411212",
    87: "421112",
    88: "421211",
    89: "212141",
    90: "214121",
    91: "412121",
    92: "111143",
    93: "111341",
    94: "131141",
    95: "114113",
    96: "114311",
    97: "411113",
    98: "411311",
    99: "113141",
    100: "114131",
    101: "311141",
    102: "411131",
    103: "211412",
    104: "211214",
    105: "211232",
    106: "2331112",
}


def encode(text):
    """Return the symbol values for text (printable ASCII 32-126), with start, check symbol and stop."""
    if not text or any(not (32 <= ord(ch) <= 126) for ch in text):
        raise ValueError("barcode text must be 1 or more printable ASCII characters")
    values = [ord(ch) - 32 for ch in text]
    checksum = (START_B + sum(pos * v for pos, v in enumerate(values, start=1))) % 103
    return [START_B] + values + [checksum, STOP]


def modules(text):
    """The barcode as a string of 1 (bar) and 0 (space) modules."""
    out, bar = [], True
    for symbol in encode(text):
        for w in WIDTHS[symbol]:
            out.append(("1" if bar else "0") * int(w))
            bar = not bar
        bar = True                                   # every symbol starts with a bar
    return "".join(out)


def svg(text, module_px=2, height_px=70, quiet=10):
    """SVG markup of the barcode with quiet zones on both sides."""
    mods = modules(text)
    width = (len(mods) + 2 * quiet) * module_px
    rects, i = [], 0
    while i < len(mods):
        if mods[i] == "1":
            j = i
            while j < len(mods) and mods[j] == "1":
                j += 1
            rects.append('<rect x="%d" y="0" width="%d" height="%d"/>' % ((i + quiet) * module_px, (j - i) * module_px, height_px))
            i = j
        else:
            i += 1
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" width="%d" height="%d" role="img" aria-label="barcode %s">'
            '<rect width="100%%" height="100%%" fill="#fff"/><g fill="#000">%s</g></svg>' % (width, height_px, width, height_px, text, "".join(rects)))
