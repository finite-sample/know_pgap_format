"""The Texas news-source codes are labels with no natural order."""

import unittest
from unittest.mock import patch

import numpy as np
import pandas as pd
from study2 import DATA, texas


class TexasNewsTest(unittest.TestCase):
    def test_recoding_the_labels(self):
        data = pd.read_stata(
            DATA / "tx_lyceum/Texas Lyceum 2012 Data.dta",
            convert_categoricals=False,
        )
        published = list(texas())
        indicators = list(texas(categorical_news=True))
        data["news"] = data.news.replace({1: 7, 7: 1})
        with patch.object(pd, "read_stata", return_value=data):
            relabeled = list(texas(categorical_news=True))
            linear = list(texas())

        for j in range(2):
            original = published[j][1][0]
            fit = indicators[j][1][0]
            swapped = relabeled[j][1][0]
            self.assertEqual(fit.nobs, 752)
            refusal = fit.model.exog_names.index("news_10")
            self.assertEqual(fit.model.exog[:, refusal].sum(), 4)
            np.testing.assert_array_equal(
                original.model.data.row_labels, fit.model.data.row_labels
            )
            np.testing.assert_allclose(
                published[j][0][0].params, indicators[j][0][0].params
            )
            terms = [v for v in fit.params.index if "times" in v]
            self.assertEqual(len(terms), 2)
            for attr in ("params", "bse", "pvalues"):
                np.testing.assert_allclose(
                    getattr(fit, attr)[terms], getattr(swapped, attr)[terms]
                )
            self.assertFalse(
                np.allclose(
                    original.params[terms], linear[j][1][0].params[terms]
                )
            )
