import unittest

import matplotlib.pyplot as plt

from eqtm.plotting import _format_axes, _wrap_axis_label


class PlottingFormatTests(unittest.TestCase):
    def test_wrap_axis_label_keeps_units_together(self):
        label = "MAE, precipitation trend (mm season$^{-1}$ year$^{-1}$)"

        wrapped = _wrap_axis_label(label, width=30)

        self.assertIn(
            "(mm\N{NO-BREAK SPACE}season$^{-1}$\N{NO-BREAK SPACE}year$^{-1}$)",
            wrapped,
        )
        self.assertNotIn("(mm\n", wrapped)
        self.assertNotIn("season$^{-1}$\nyear$^{-1}$", wrapped)

    def test_format_axes_places_legend_above_plot(self):
        fig, ax = plt.subplots()
        ax.plot([0, 1], [0, 1], label="Series")
        legend = ax.legend()

        _format_axes(ax)

        anchor = legend.get_bbox_to_anchor()._bbox
        self.assertEqual(legend._loc, 8)  # lower center
        self.assertEqual(anchor.x0, 0.5)
        self.assertEqual(anchor.y0, 1.04)
        plt.close(fig)

    def test_format_axes_respects_fixed_x_ticks(self):
        fig, ax = plt.subplots()
        ax._eqtm_fixed_x_ticks = (500, 1500, 2500)

        _format_axes(ax)

        self.assertEqual(list(ax.get_xticks()), [500, 1500, 2500])
        plt.close(fig)


if __name__ == "__main__":
    unittest.main()
