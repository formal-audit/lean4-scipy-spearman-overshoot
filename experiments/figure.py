"""Plot tie-free release failures and the bounded Student transformation."""

from replay import normalization

navy, green, red = "#112D48", "#007A72", "#B33B1A"
print('<svg xmlns="http://www.w3.org/2000/svg" width="960" height="418" viewBox="0 0 960 418">')
print('<title>Spearman endpoint overshoots and the Student transform</title>')
print('<rect width="960" height="418" fill="white"/>')
print('<g font-family="DejaVu Sans">')


def label(x, y, text, size=16, align="start", color=navy, bold=False):
    weight = "bold" if bold else "normal"
    print(f'<text x="{x}" y="{y}" text-anchor="{align}" fill="{color}" '
          f'font-weight="{weight}" font-size="{size}">{text}</text>')


def box(x, y, w, h, color):
    print(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{color}"/>')


label(22, 33, "Perfect order after pairwise omission", 23, bold=True)
label(22, 63, "Each column is a sample size. Red marks a rounded correlation above 1 and a p-value of 1.")
for n in range(3, 131):
    hit = normalization(n) > 1.
    box(34+(n-3)*7, 82, 6, 36, red if hit else "#DBE6EC")
for n in [3, 16, 32, 48, 64, 80, 96, 112, 130]:
    label(37+(n-3)*7, 141, str(n), align="middle")
box(22, 163, 913, 1, "#ADC6D3")
label(22, 199, "Bounded statistic   t² / (df + t²)", 22, bold=True)
label(22, 226, "At the endpoint the statistic is 1. A positive overshoot sends it to 0.")
for row, (r, outcome, fixed) in enumerate([
        ("1 − 2⁻⁵³", "near 1", "near 1"), ("1", "1", "1"), ("1 + 2⁻⁵²", "0", "1")]):
    y = 277+row*43
    label(75, y+23, r, 19)
    for x, text in [(330,outcome),(635,fixed)]:
        box(x, y, 260, 34, red if text == "0" else green)
        label(x+130, y+24, text, 18, "middle", "white", True)
for x, heading in [(75,"Correlation"),(330,"Release"),(635,"Project coefficient")]:
    label(x, 262, heading, 17, bold=True)
print("</g></svg>")
