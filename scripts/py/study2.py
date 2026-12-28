"""Reproduce Tables 3–5 of Shen, Sood and Weitzel (2025)."""

import argparse
from pathlib import Path

import pandas as pd
import statsmodels.api as sm

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / "data"
PARTY = "Congenial"
CUE = "Democratic cue"
GUESS = "Democratic cue w/ guess cue"


def regressions(correct, democrat, cues, controls, factors):
    """Compare the D minus R accuracy gap with the gap in the reference arm."""
    design = pd.DataFrame({PARTY: democrat, **cues}, dtype=float)
    for label in cues:
        design[PARTY + r" $\times$ " + label] = design[PARTY] * design[label]
    design["Constant"] = 1.0
    adjusted = design.join(controls).dropna()

    # One YouGov income bracket has a single observation. Its dummy fits it
    # exactly (leverage one), so HC3 would divide by zero. Absorb that dummy
    # by omitting its row from the fit. It contributes zero residual and no
    # degrees of freedom. Keep it in the reported N and total sum of squares.
    if "faminc" in factors:
        adjusted_fit = adjusted[adjusted.faminc.duplicated(keep=False)]
    else:
        adjusted_fit = adjusted
    adjusted_fit = pd.get_dummies(
        adjusted_fit, columns=factors, drop_first=True, dtype=float
    )
    for matrix, sample in [
        (design, design.index),
        (adjusted_fit, adjusted.index),
    ]:
        model = sm.OLS(correct.loc[matrix.index], matrix).fit(
            cov_type="HC3", use_t=True
        )
        y = correct.loc[sample]
        r2 = 1 - model.ssr / ((y - y.mean()) ** 2).sum()
        yield model, len(sample), r2


def yougov():
    factors = "gender race educ marstat employ newsint faminc".split()
    columns = ["pid2", "qpk7", "qpk8", "qpk7_insert", "birthyr"] + factors
    data = pd.read_csv(DATA / "survey_exp/selex.csv", usecols=columns)
    d = data[data.pid2.isin(["Democrat", "Republican"])]
    # Both questions use the same randomized wording. A skip scores zero.
    cues = {CUE: d.qpk7_insert.str.contains("when Democrats retained control")}
    for item in ("qpk7", "qpk8"):
        yield from regressions(
            d[item].fillna("").eq("Gone Down").astype(float),
            d.pid2.eq("Democrat"),
            cues,
            d[["birthyr"] + factors],
            factors,
        )


def texas():
    data = pd.read_stata(
        DATA / "tx_lyceum/Texas Lyceum 2012 Data.dta",
        convert_categoricals=False,
    )
    # Stata's encode ranks observed birth years before selecting partisans.
    data["agecohort"] = data.ageo.where(data.ageo.ne("")).rank(method="dense")
    d = data[data.pid.isin([1, 2])]
    factors = (
        "married children schoolm1 income edu religion race libcon gender"
    ).split()
    controls = d[["news", "agecohort"] + factors]
    for item, arm, key, labels in [
        ("q45", d.sel03, 2, {1: "Neutral cue", 3: CUE}),
        ("q46", d.sel04, 3, {2: CUE, 3: GUESS}),
    ]:
        # One Q45 record has two responses. Both score zero. Check directly
        # that the assigned arm gives the same score as the Stata OR rule.
        answers = d[[item + suffix for suffix in "abc"]]
        assigned = answers.where(
            pd.DataFrame({col: arm.eq(i) for i, col in enumerate(answers, 1)})
        ).sum(axis=1, min_count=1)
        correct = assigned.eq(key)
        if assigned.isna().any() or not correct.equals(
            answers.eq(key).any(axis=1)
        ):
            raise ValueError(f"Inconsistent wording assignment for {item}")
        cues = {name: arm.eq(code) for code, name in labels.items()}
        yield list(
            regressions(
                correct.astype(float), d.pid.eq(1), cues, controls, factors
            )
        )


def coefficient(value, p):
    for threshold, marker in [
        (0.001, "***"),
        (0.01, "**"),
        (0.05, "*"),
        (0.1, "+"),
    ]:
        if p < threshold:
            return rf"{value:.3f}\sym{{{marker}}}"
    return f"{value:.3f}"


def fragment(models):
    """Use the same row order, precision and significance marks as esttab."""
    lines = []

    def row(label, values):
        lines.append(" & ".join([label, *values]) + r" \\")

    def centered(label, values):
        row(label, [rf"\multicolumn{{1}}{{c}}{{{v}}}" for v in values])

    centered("", [f"({i+1})" for i in range(len(models))])
    lines.append(r"\midrule")
    fits = [fit for fit, _, _ in models]
    for label in fits[0].params.index:
        row(
            label,
            [coefficient(m.params[label], m.pvalues[label]) for m in fits],
        )
        row("", [f"({m.bse[label]:.3f})" for m in fits])
        row("", [f"[{m.pvalues[label]:.3f}]" for m in fits])
    lines.append(r"\midrule")
    row("R$^2$", [f"{r2:.3g}" for _, _, r2 in models])
    centered("Demographic controls", ["No", "Yes"] * (len(models) // 2))
    centered("Respondents", [f"{n:,}" for _, n, _ in models])
    return "\n".join(lines) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--check", action="store_true", help="Compare without writing"
    )
    args = parser.parse_args()
    unemp, tax = texas()
    tables = {
        "yougov": list(yougov()),
        "texas-unemp": unemp,
        "texas-fedtax": tax,
    }
    for name, models in tables.items():
        table = ROOT / "tabs" / f"{name}-reg-table-fragment.tex"
        text = fragment(models)
        if args.check:
            # Ignore Stata's variable spacing between table cells.
            if "".join(table.read_text().split()) != "".join(text.split()):
                raise SystemExit(f"{table.name} differs from the replication")
        else:
            table.write_text(text)
        print(table.name, [n for _, n, _ in models])


if __name__ == "__main__":
    main()
