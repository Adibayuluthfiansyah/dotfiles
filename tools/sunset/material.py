"""Resolve the approved plates on Omarchy theme-set, never at shell startup."""
from pathlib import Path
import json
import re
import tomllib


def mix(a, b, amount):
    return bytes(round(x + (y - x) * amount) for x, y in zip(a, b))


def luminance(color):
    def linear(v):
        return v / 3294.6 if v <= 10 else ((v / 255 + .055) / 1.055) ** 2.4
    return sum(w * linear(v) for w, v in zip((.2126, .7152, .0722), color))


def contrast(a, b):
    x, y = sorted((luminance(a), luminance(b)))
    return (y + .05) / (x + .05)


def colors(theme):
    def read(key, alternate):
        value = theme.get(key) or theme[alternate]
        if not re.fullmatch('#?[0-9a-fA-F]{6}', value):
            raise ValueError(f'Invalid Omarchy {key}')
        return bytes.fromhex(value.lstrip('#'))

    bg = read('background', 'color0')
    fg = read('foreground', 'color7')
    accent = read('accent', 'foreground')
    far = max((bytes(3), bytes([255]*3)), key=lambda c: contrast(c, bg))
    light = luminance(bg) > .179

    def legible(color, ratio):
        for step in range(21):
            result = mix(color, far, step / 20)
            if contrast(result, bg) >= ratio:
                return result
        return far

    ink = legible(mix(fg, far, .94 if light else .68), 7)
    fg = legible(mix(fg, far, .62 if light else 0), 6)
    accent = legible(mix(accent, far, .34 if light else 0), 5.5)
    seat = mix(bg, accent, .20)
    if contrast(ink, seat) < 4.5:
        seat = bg
    start = .45 if light else .28
    ramp = [mix(bg, accent, start+(1-start)*i/7) for i in range(8)]
    ramp += [mix(accent, ink, i/5) for i in range(1, 6)]
    return {**{str(i): v for i, v in enumerate(ramp)}, 'ink': ink,
            'label': legible(mix(accent, fg, .48), 6), 'edge': ramp[2],
            'fg': fg, 'bg': bg, 'seat': seat, 'accent': accent,
            'pane': legible(mix(bg, accent, .78), 3.0),
            'quiet': legible(mix(bg, fg, .68), 4.5), 'shade': mix(bg, accent, .51)}


def resolve(theme):
    plates = Path(__file__).parent / 'plates'
    palette = colors(tomllib.loads(theme.read_text()))

    def ansi(match):
        if match[1].startswith("orbit"):
            n = int(match[1][5:])
            f = (n % 24) / 23
            bg, bright, accent = palette['bg'], palette['ink'], palette['accent']
            hue = mix(accent, bright, .74) if n < 24 else accent
            ink = mix(mix(bg, hue, .30 + .70*f**1.08), bright, max(0, f-.76)*2.5)
            return '38;2;' + ';'.join(map(str, ink))
        return '38;2;' + ';'.join(map(str, palette[match[1]]))

    output = {}
    for mode in ('', '-wide', '-narrow', '-minimal'):
        name = 'config' + mode + '.jsonc'
        text = (plates / 'Volumetric' / name).read_text()
        result = re.sub('@([a-z0-9]+)@', ansi, text)
        json.loads(result)
        output['fastfetch/' + name] = result
    output['fastfetch/config-ansi.jsonc'] = output['fastfetch/config.jsonc']
    status = (plates / 'Crest.tpl').read_text()
    output['tmux/conf/theme.conf'] = re.sub('@([a-z]+)@', lambda m: '#' + palette[m[1]].hex(), status)
    return output
