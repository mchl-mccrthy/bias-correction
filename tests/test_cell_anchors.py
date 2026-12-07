import unittest
import warnings

import numpy as np
import pandas as pd

from eqtm.core import mapquantilestimestep
from eqtm.spatial import cellanchors
from eqtm.trends import interptrends


class CellAnchorTests(unittest.TestCase):
    def test_shared_cell(self):
        x, y = np.meshgrid([0., 1., 2.], [0., 1.])
        with warnings.catch_warnings(record=True) as caught:
            warnings.simplefilter("always")
            a = cellanchors([1.9, .1, .2], [.1, .1, .2], x, y, x * 10,
                            "projected", 10, 1, ["C", "A", "B"], "pr")
        self.assertEqual(len(caught), 1)
        self.assertRegex(str(caught[0].message), r"pr.*\(0.0, 0.0\): A, B")
        np.testing.assert_array_equal(a.station_cells, [2, 0, 0])
        raw = np.full(x.shape, 2.)
        q = np.ones((1, 3, 1))
        for typ in ("additive", "multiplicative"):
            for vals, expected in (([8., 2., 6.], [4., 6., 8.]), ([8., 2., np.nan], [2., 5., 8.])):
                vals, expected = np.array(vals), np.array(expected)
                _, b = mapquantilestimestep(raw, a, q, vals.reshape(q.shape),
                                            pd.Timestamp("2000-01-01"), "whole", typ)
                np.testing.assert_allclose(b[0], expected)
                st = raw[0,0] + vals if typ == "additive" else raw[0,0] * vals
                trends = interptrends(st[None,:], a, raw[:,:,None], typ)
                np.testing.assert_allclose(trends[0,:,0], 2 + expected if typ == "additive" else 2 * expected)
        np.testing.assert_allclose(a.interpolate(np.array([8., np.nan, np.nan]))[:3], [8, 8, 8])
        np.testing.assert_allclose(a.interpolate(np.array([8., np.nan, np.nan]), neutral=1)[:3], [1, 4.5, 8])

    def test_grid_elevations_set_weights_between_distinct_anchors(self):
        x, y = np.meshgrid([0., 1., 2.], [0., 1.])
        z = np.array([[0., 0., 10.], [0., 0., 10.]])
        a = cellanchors([1.9, .1], [.1, .1], x, y, z, "projected", 1, 1, ["B","A"], "tas")
        actual = a.interpolate(np.array([8., 2.])).reshape(x.shape)[0]
        np.testing.assert_allclose(actual, [2, (2 + 8/np.sqrt(101))/(1 + 1/np.sqrt(101)), 8])
