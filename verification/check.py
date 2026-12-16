"""Exact checks for Kihel quintuples. Only the finite search uses a bounded box."""
from fractions import Fraction as Q
from itertools import combinations
from math import gcd, isqrt, lcm, prod

if not __debug__:
    raise RuntimeError("Run without Python optimization")

rows = [
    (7020**4, [56784, 3536, 450000, 507, 767637], [28080, 56160, 16848, 91260, 14820]),
    (38220**4, [152100, 5070, 7022925, 13312, 360150], [114660, 267540, 49140, 210210, 92820]),
    (-22046095636929, [8281, 7938, 5265, 3185, 169], [819, 1092, 1911, 2457, 5733]),
]
d, A = 63, 126**2


def build(z, s, L):
    factors = [x**4 - s for x in z]
    assert len(set(factors)) == 5 and min(factors) > 0 and prod(factors) == L**4
    b = [L / f for f in factors]
    H = lcm(*(q.denominator for q in b + z))
    entries, roots = ([v*H for v in seq] for seq in (b, z))
    assert all(u.denominator == 1 for u in entries + roots)
    entries, roots = list(map(int, entries)), list(map(int, roots))
    t = H**4 * s
    for i, y in enumerate(roots):
        assert prod(entries[:i] + entries[i+1:]) + t == y**4
    return (t, entries, roots), b


def residue(v):
    return v.numerator * pow(v.denominator, -1, 11) % 11


def examples():
    for t, a, roots in rows:
        assert t and len(a) == len(set(a)) == len(roots) == 5
        assert min(a + roots) > 0 and gcd(*a) == 1
        for subset in combinations(a, 4):
            i, = set(a) - set(subset)
            n = prod(subset) + t
            y = isqrt(isqrt(n))
            assert y == roots[a.index(i)] and y**4 == n
            print(f"shift {t} omit {i}: {n} = {y}^4")
    assert rows[-1][0] == -d*d*273**4


def search():
    choices = []
    for p in range(2, 20):
        for q in range(1, p):
            n = p**4 - q**4
            for r in [2, 3, 5, 7, 11, 13, 17]:
                while n % r == 0:
                    n //= r
            if n == 1 and gcd(p, q) == 1:
                choices.append(Q(p, q))
    hits = []
    for z in combinations(choices, 5):
        n = prod(x.numerator**4 - x.denominator**4 for x in z)
        if isqrt(isqrt(n))**4 == n:
            hits.append(set(z))
    assert (len(choices), len(hits)) == (24, 3)
    print("restricted search:", len(choices), "fractions,", len(hits), "hits")
    for i, (zs, L) in enumerate([("4 8 12/5 13 19/9", Q(6188, 3)),
                                 ("3 7 9/7 11/2 17/7", Q(15600, 49))]):
        z = list(map(Q, zs.split()))
        assert set(z) in hits and build(z, 1, L)[0] == rows[i]


def local():
    t, a, _ = rows[2]
    assert (t % 11, list(map(residue, a))) == (10, [9, 7, 7, 6, 4])
    S = {i**4 % 11 for i in range(11)}
    D = {prod(c) % 11 for c in combinations(a, 3)}
    assert D == {1, 3, 4, 7, 8, 9, 10} and S == {0, 1, 3, 4, 5, 9}
    candidates = set(range(11))
    for c, expect in zip([1, 3, 4, 9], [[1, 2, 4, 5, 6, 10], [2, 4, 5], [4], []]):
        candidates = {u for u in candidates if (c*u + t) % 11 in S}
        assert sorted(candidates) == expect
    for sign in [-1, 1]:
        for u in range(11):
            assert any((sign*c*u + t) % 11 not in S for c in D)
            if u:
                assert any(sign*c*u % 11 not in S for c in D)
    print("both signs: integral and pole tests passed")


def chord(B, C):
    x, y = B
    u, v = C
    m = (3*x*x + A)/(2*y) if B == C else (v-y)/(u-x)
    X = m*m - x - u
    Y = m*(x-X) - y
    assert X*x*u == (y-m*x)**2 and Y*Y == X**3 + A*X
    return X, Y


def orbit():
    P = (Q(18), Q(540))
    U = chord(P, P)
    T, V = chord(P, U), chord(U, U)
    assert U[0] == Q(5184, 25) and V[0] == Q(2737277761, 181710400)
    assert [tuple(map(residue, B)) for B in (P, U, T, V)] == [(7,1),(1,9),(6,5),(3,5)]
    for j in range(5):  # Regression only. Infinitude is proved in the paper.
        a, b = V
        assert a.numerator % 2 == 1 and (a.denominator & -a.denominator) == 2**(6+2*j)
        assert (residue(a), residue(b)) == (3, 5 if j % 2 == 0 else 6)
        X, Y = chord((a, (-1)**j*b), (T[0], -T[1]))
        assert (residue(X), residue(Y)) == (7, 1)
        x = Q(isqrt((X/2).numerator), isqrt((X/2).denominator))
        r = abs(Y)/(2*X)
        assert x*x*2 == X and x*x + (d/x)**2 == 2*r*r
        z = [x, Q(4), Q(7), Q(9), d/x]
        row, values = build(z, -d*d, 130*d*r)
        if j == 0:
            assert row == rows[2] and x == 3 and r == 15
        scaled = [residue(273*v) for v in values]
        assert scaled in ([9,7,7,6,4], [2,4,4,5,7])
        print("test j =", j, "scaled residues", scaled, "max bits", max(row[1]).bit_length())
        V = chord(V, V)


if __name__ == "__main__":
    examples()
    search()
    local()
    orbit()
    print("PASS")
