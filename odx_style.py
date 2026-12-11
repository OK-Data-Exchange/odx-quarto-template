"""Optional ODX brand helpers for Python-based reports: applies the brand's colors, a great_tables theme, and a basic matplotlib style.

The template works without these (any language gets the brand's layout, fonts and plain-table styling). They're for
making great_tables tables and matplotlib charts match. Everything is read from _brand.yml, so a brand change there
carries through here too.

Keep this file next to the report, and import it there:

    from odx_style import COLORS, PALETTE, odx_table, use_odx_matplotlib

    use_odx_matplotlib()                      # do this once, in the setup chunk, to apply to all charts
    odx_table(GT(df).tab_header("Title"))     # use this to create a great_tables style table
    odx_table(GT(df), width=0.8)              # optional: set the table's width (default is to fit its content)
"""

from pathlib import Path

import yaml

# The extension's folder, where Quarto installs the brand and its fonts
EXTENSION = Path(__file__).parent / "_extensions" / "OK-Data-Exchange" / "odx"
BRAND = yaml.safe_load((EXTENSION / "_brand.yml").read_text())

# The brand's palette by name, e.g. COLORS["plum"] (see _brand.yml for what each is for)
COLORS = BRAND["color"]["palette"]

# Series colors for charts, in the order they get used automatically: the two main brand colors, then the support colors (yellow last, since it's the lightest)
PALETTE = [COLORS[name] for name in ["plum", "pink", "blue", "green", "yellow"]]

FONT = BRAND["typography"]["base"]["family"]
FONTS = [FONT, "Helvetica Neue", "Arial", "sans-serif"]


def lighten(hex_color, amount):
    """Mix a "#rrggbb" color with white: amount=0 keeps it, amount=1 is white."""
    rgb = [int(hex_color[i:i + 2], 16) for i in (1, 3, 5)]
    return "#" + "".join(f"{round(c + (255 - c) * amount):02x}" for c in rgb)


# A neutral gray for chart axes (the guidelines have no gray, so it's black, lightened; the same as the PDF's gray text)
GRAY = lighten(COLORS["black"], 0.45)


def odx_table(gt, width=None, col_widths=None):
    """Style a great_tables GT in the ODX brand: plum column labels, light stripes, no heavy borders.

    width: how wide the table is, the same in the PDF and the HTML. Leave it out to fit the table to its content,
        or give a share of the page width: 1 for full width, 0.8 for 80%, etc.
    col_widths: optional relative column widths as a dict, e.g. {"measure": 3, "year_1": 1, "year_2": 1}. They're scaled
        to add up to `width` (full width if `width` is left out). Without them, a table with a `width` gets wider
        columns for longer text.
    """
    if width is None and col_widths:
        width = 1
    # The HTML sizes tables by `table_width` and the PDF by the column widths, so both get set from the one `width`
    gt = gt.tab_options(table_width="auto" if width is None else f"{width * 100:g}%")
    if width is not None:
        if not col_widths:
            # Sized by the longest text in each column (great_tables has no public way to list the columns, hence the `_`s)
            shown = [col for col in gt._boxhead if col.visible]
            col_widths = {col.var: max([len(str(col.column_label))] + [len(str(v)) for v in gt._tbl_data[col.var]])
                          for col in shown}
        total = sum(col_widths.values())
        gt = gt.cols_width({col: f"{width * weight / total:.2%}" for col, weight in col_widths.items()})
    return (
        gt.opt_table_font(font=FONTS)
        .opt_row_striping()
        .tab_options(
            table_font_color=COLORS["black"],
            table_font_size="14px",
            table_border_top_style="hidden",
            table_border_bottom_color=COLORS["plum"],
            heading_align="left",
            heading_title_font_size="17px",
            heading_title_font_weight="bold",  # Typst only understands named weights, not "600"
            heading_subtitle_font_size="14px",
            heading_border_bottom_style="hidden",
            column_labels_background_color=COLORS["plum"],
            column_labels_font_weight="bold",
            column_labels_border_top_style="hidden",
            column_labels_border_bottom_style="hidden",
            table_body_hlines_color=COLORS["pinkgray"],
            table_body_border_bottom_color=COLORS["plum"],
            stub_border_color=COLORS["pinkgray"],
            row_striping_background_color=lighten(COLORS["pinkgray"], 0.55),  # the same stripe color as the other tables
            row_striping_include_stub=True,  # stripe the row labels too
            source_notes_font_size="12px",
        )
    )


def use_odx_matplotlib():
    """Style every matplotlib chart after this in the brand: its colors, Inter, and a light, minimal look."""
    import matplotlib as mpl
    from cycler import cycler
    from matplotlib import font_manager

    # Use Inter from the template's own font files, so charts don't depend on it being installed on the computer
    for font_file in sorted((EXTENSION / "fonts").glob("*.ttf")):
        font_manager.fontManager.addfont(str(font_file))

    mpl.rcParams.update({
        "font.family": "sans-serif",
        "font.sans-serif": FONTS,
        "font.size": 10,
        "text.color": COLORS["black"],
        "axes.prop_cycle": cycler(color=PALETTE),
        "axes.edgecolor": GRAY,
        "axes.labelcolor": COLORS["black"],
        "axes.titlesize": 12,
        "axes.titleweight": 600,
        "axes.titlelocation": "left",
        "axes.titlecolor": COLORS["plum"],
        "axes.spines.top": False,
        "axes.spines.right": False,
        "axes.grid": True,
        "axes.grid.axis": "y",
        "axes.axisbelow": True,
        "grid.color": COLORS["pinkgray"],
        "grid.linewidth": 0.8,
        "xtick.color": GRAY,
        "ytick.color": GRAY,
        "xtick.labelcolor": COLORS["black"],
        "ytick.labelcolor": COLORS["black"],
        "xtick.major.size": 0,
        "ytick.major.size": 0,
        "xtick.major.pad": 6,  # keeps the first x label clear of the y axis's "0" label
        "axes.xmargin": 0.08,  # add a little room before the first and after the last point
        "legend.frameon": False,
        "figure.facecolor": COLORS["white"],
        "savefig.bbox": "tight",
    })
