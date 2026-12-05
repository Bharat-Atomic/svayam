""" SEM Simulator V2 (25 Nov 2026), from SEM_Simulator_V1.py:
    - immersion tabs (BARC SEM (Immersion), HITACHI SEM (Immersion)) removed
    - BARC SEM tab: 'Geometry' pull-down recalls a shape from the geometry library (D:/FESEM_V1/geometries, geo.py);
      'BARC file (parametric)' keeps the V1 behaviour (BARC_geometry from BARCSEM_PyFEMM_13Oct26.py)
    - BARC SEM tab: 'Save Geometry to Git' stores the geometry on screen as a new library version and commits it """
import os
import sys

# The PyFEMM modules chdir to D:/pyfemm-0.1.1 on import, so find them by this file's folder, not the cwd

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import datetime
import importlib
import json
import random
import re
import shutil
import subprocess

import numpy as np

from BARCSEM_PyFEMM_13Oct26 import BARC_Brz_data, BARC_geometry
from femm_materials import MATERIALS

#from BARCSEM_PyFEMM_18Nov26_ObjOpt import BARC_Brz_data, BARC_geometry
from Hitachi_S2300_PyFEMM_15Oct2026 import Hitachi_Brz_data, Hitachi_geometry
from PyFEMM_BField_Generator import ThreeLens_Brz_data, ThreeLens_geometry

try:
    from tag_vertices import vertex_tag
except ImportError:              # tag_vertices.py is not in the code dump: label vertices <part>.<index>
    def vertex_tag(i, part_no):
        return f"{part_no}.{i}"
import femm

try:
    import BARC_Thermal_PyFEMM  # steady-state coil heating (PyFEMM Heat Analysis button)
except ImportError:              # not in the code dump: no PyFEMM Heat Analysis button
    BARC_Thermal_PyFEMM = None
try:
    import geo  # geometry library: geo.py, shapes in geometries/
except ImportError:              # not in the code dump: no Geometry pull-down or Save Geometry to Git
    geo = None
import math
import textwrap

from matplotlib.backends.backend_qt5agg import FigureCanvasQTAgg as FigureCanvas
from matplotlib.backends.backend_qt5agg import NavigationToolbar2QT
from matplotlib.colors import BoundaryNorm, ListedColormap
from matplotlib.figure import Figure
from matplotlib.patches import Polygon
from matplotlib.path import Path
from PyQt5.QtCore import QLocale, QSize, Qt, QTimer
from PyQt5.QtGui import QBrush, QColor, QFont
from PyQt5.QtWidgets import (
    QApplication,
    QCheckBox,
    QComboBox,
    QDialog,
    QDialogButtonBox,
    QDoubleSpinBox,
    QFormLayout,
    QGridLayout,
    QGroupBox,
    QHBoxLayout,
    QHeaderView,
    QLabel,
    QLineEdit,
    QMainWindow,
    QMessageBox,
    QPushButton,
    QSpinBox,
    QTableWidget,
    QTableWidgetItem,
    QTabWidget,
    QVBoxLayout,
    QWidget,
)
from scipy.integrate import simpson, solve_ivp
from scipy.interpolate import (
    BivariateSpline,
    RegularGridInterpolator,
    bisplev,
    interp1d,
    make_interp_spline,
)


class NumberBox(QDoubleSpinBox):
    """ QDoubleSpinBox that shows its value without trailing zeros and always uses '.' as the decimal point """

    def __init__(self, value, decimals=3, step=0.1, minimum=-1e9, maximum=1e9):
        super().__init__()
        self.setLocale(QLocale.c())
        self.setDecimals(decimals)
        self.setRange(minimum, maximum)
        self.setSingleStep(step)
        self.setValue(float(value))

    def _capped(self, size):
        """ At most ~7 digits wide: the default width fits the whole range (up to 1e9 with decimals) """
        return QSize(min(size.width(), self.fontMetrics().horizontalAdvance('0') * 7 + 22), size.height())

    def sizeHint(self):
        return self._capped(super().sizeHint())

    def minimumSizeHint(self):
        return self._capped(super().minimumSizeHint())

    def textFromValue(self, value):
        text = f"{value:.{self.decimals()}f}"
        return text.rstrip('0').rstrip('.') if '.' in text else text


# (label keyword, decimals, step, minimum, maximum) - the first keyword found in a field's label is used
INPUT_SPECS = [
    ("Turns",   0, 10,  0,     1e6),
    ("Current", 3, 0.01, -100,  100),
    ("(kV)",    2, 0.1,    0.01,  1000),
    ("(mrad)",  4, 0.01, 0,     1000),
    ("(ns)",    3, 0.5,  0,     1e6),
    ("(nm)",    1, 10,   0,     1e9),
    ("(eV)",    3, 0.1,  0,     100),
    ("RLim",    2, 0.5,  0.01,  1000),
    ("Scaling", 2, 1,    0.01,  1e9),       # before "Dia": "Beam Diameter Scaling" contains both
    ("Dia",     3, 0.01, 0.001, 1000),
    ("sigma",   3, 0.5,  0.001, 1e4),       # before "(mm)": a Gaussian width must be positive
    ("(mm)",    2, 0.1,    -1e4,  1e4),
    ("(T)",     4, 0.01, -100,  100),
    ("Scale",   3, 0.05, -100,  100),
]


def number_box(label, value):
    """ NumberBox with the decimals, step and range that suit the field named by label """
    for key, decimals, step, minimum, maximum in INPUT_SPECS:
        if key in label:
            return NumberBox(value, decimals, step, minimum, maximum)
    return NumberBox(value)


def number(widget):
    """ Numeric value of an input: a spin box's value, or a fixed QLabel's text """
    return widget.value() if isinstance(widget, (QSpinBox, QDoubleSpinBox)) else float(widget.text())


# Lens-model modules reloaded by Draw Geometry / Generate B Field
LENS_MODULES = ('femm_materials', 'PyFEMM_BField_Generator', 'BARCSEM_PyFEMM_13Oct26', 'Hitachi_S2300_PyFEMM_15Oct2026',
                'BARC_Thermal_PyFEMM')
THERMAL_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'BARC_Thermal_GUI')        # results of the PyFEMM Heat Analysis button

# |B| map of Update Plot: one flat colour per band (T), tuned to show iron saturation. Calm blues for the normal
# working range, warning colours as the iron nears saturation, B_SAT_OVER above the last edge. Set the edges from
# the knee of the yoke material's B-H curve (femm_materials.py); len(B_BAND_COLORS) = len(B_BAND_EDGES) - 1.
# cooling options of PyFEMM Heat Analysis: (BARC_Thermal_PyFEMM.COOLING key, pull-down text)
COOLING_CHOICES = (('air', 'Air cooled (natural convection)'), ('jacket', 'Water cooled: outer jacket'),
                   ('coil', 'Water cooled: coil sleeves'), ('both', 'Water cooled: jacket + coil sleeves'))

B_BAND_EDGES = [0, 0.4, 0.8, 1.2, 1.4, 1.5, 1.6, 1.7]
B_BAND_COLORS = ['#f7fbff', '#c6dbef', '#6baed6', '#2171b5',    # 0 - 1.4 T: normal working range
                 '#ffd92f', '#fd8d3c', '#e31a1c']                # 1.4 - 2.0 T: approaching saturation
B_SAT_OVER = '#c51b8a'                                           # > 2.0 T: saturated


def b_band_colormap():
    """ (cmap, norm) for the stepped |B| map from B_BAND_EDGES / B_BAND_COLORS / B_SAT_OVER """
    cmap = ListedColormap(B_BAND_COLORS)
    cmap.set_over(B_SAT_OVER)
    return cmap, BoundaryNorm(B_BAND_EDGES, cmap.N)     # values above the last edge take the 'over' colour


# ------------------------------------------------------------------------------ geometry library (geo.py)
PARAMETRIC = "BARC file (parametric)"          # first entry of the Geometry pull-down: V1 behaviour
REPO = os.path.dirname(os.path.abspath(__file__))
# polygon keys of the library files <-> part names and kinds of BARC_geometry
LIB_PARTS = (('condensor_pts', 'Condensor Yoke', 'yoke'), ('pole_pts', 'Condensor Pole', 'yoke'),
             ('cond_coil', 'Condensor Coil', 'coil'), ('Obj_pts', 'Objective Yoke', 'yoke'),
             ('Obj_coil', 'Objective Coil', 'coil'))


def library_parts(name):
    """ Library geometry as BARC_geometry returns it: [(part name, 'yoke'|'coil', [[r, z], ...]), ...] """
    g = geo.load(name)
    polys = g['polys']
    return [(part, kind, [list(p) for p in polys[key]]) for key, part, kind in LIB_PARTS] + \
           [(f"{e['name']} (mu_r {e['mu_r']:g})", 'yoke', [list(p) for p in e['pts']]) for e in geo.extra_parts(g)]


def parts_to_polys(parts):
    """ BARC_geometry output -> library polygon dict {condensor_pts: [[r, z], ...], ...} """
    by_name = {part: pts for part, kind, pts in parts}
    missing = [part for key, part, kind in LIB_PARTS if part not in by_name]
    if missing:
        raise ValueError(f"geometry has no part(s) {missing}")
    return {key: [[float(r), float(z)] for r, z in by_name[part]] for key, part, kind in LIB_PARTS}


def library_Brz_data(name, data_file, ncoil01, ic1, ncoil02, ic2, material='Linear'):
    """ As BARC_Brz_data, but for library geometry name: its polygons and its block labels.
        Same materials, mesh sizes and field map; saves [r, z, Br, Bz] to data_file """
    B = sys.modules['BARCSEM_PyFEMM_13Oct26']          # draw_polygon, set_block, field_map, add_iron
    g = geo.load(name)
    errs = geo.check(g)
    if errs:
        raise ValueError(f"{name}: " + "; ".join(errs))
    L = g['labels']
    ncoil01, ic1, ncoil02, ic2 = float(ncoil01), float(ic1), float(ncoil02), float(ic2)
    femm.openfemm(1)
    try:
        femm.newdocument(0)
        femm.mi_probdef(0, 'millimeters', 'axi', 1e-8)
        femm.mi_addnode(0, 0)
        parts = library_parts(name)                     # the column and any extra parts
        for part, kind, pts in parts[:len(LIB_PARTS)]:
            B.draw_polygon(pts)
        femm.mi_makeABC()
        femm.mi_addmaterial('Air', 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0)
        femm.mi_addmaterial('Coil', 1, 1, 0, 0, 58, 0, 0, 1, 3, 0, 0, 1, float(g['params'].get('coil_wire_mm', 0.73)))
        iron = B.add_iron(material, 4000)
        femm.mi_addcircprop('icoil1', ic1, 1)
        femm.mi_addcircprop('icoil2', ic2, 1)
        MESH_FINE, MESH_AIR, MESH_IRON, MESH_COIL = 0.1, 2.0, 1.0, 2.0      # as BARC_Brz_data
        z_air = max(275.0, max(z for part, kind, pts in parts for r, z in pts) + 10.0)
        B.set_block(15, z_air, 'Air', MESH_AIR)
        B.set_block(*L['cond_yoke'], iron, MESH_IRON)
        B.set_block(*L['cond_pole'], iron, MESH_FINE)
        B.set_block(*L['cond_coil'], 'Coil', MESH_COIL, 'icoil1', ncoil01)
        B.set_block(*L['obj_yoke'], iron, MESH_IRON)
        B.set_block(*L['obj_coil'], 'Coil', MESH_COIL, 'icoil2', ncoil02)
        geo.add_extra(femm, g, B.set_block, B.draw_polygon)      # extra iron parts (linear mu_r), if any
        femm.mi_saveas(os.path.join(REPO, 'BARC_Library_BField.fem').replace('\\', '/'))
        femm.mi_showmesh()
        femm.mi_analyze()
        femm.mi_loadsolution()
        zee1, zee2, ree1, ree2 = -100.0, 300.0, 0.0, 6.0                    # as BARC_Brz_data
        data = B.field_map(zee1, zee2, int((zee2 - zee1) * 4 + 1), ree1, ree2, int((ree2 - ree1) * 25 + 1),
                           'BARCSEM_field_map')
        np.save(data_file, data)
        print(f"{data_file} is saved ({name})")
        B.save_full_map(parts, data_file)              # |B| over the whole geometry (iron saturation map)
        return data
    finally:
        femm.closefemm()


def git_exe():
    for cand in (shutil.which('git'), 'C:/Program Files/Git/cmd/git.exe', 'C:/Program Files/Git/bin/git.exe'):
        if cand and os.path.isfile(cand):
            return cand
    return None


def run_git(*args):
    """ Runs git in the repository; returns (ok, output) """
    exe = git_exe()
    if exe is None:
        return False, "git was not found (looked on PATH and in C:/Program Files/Git)"
    flags = getattr(subprocess, 'CREATE_NO_WINDOW', 0)
    p = subprocess.run([exe, *args], cwd=REPO, capture_output=True, text=True, creationflags=flags)
    return p.returncode == 0, (p.stdout + p.stderr).strip()


def committed_geometries():
    """ Names of the library geometries that are committed to git (empty set if git is unavailable) """
    ok, out = run_git('ls-files', '--', 'geometries/*.json')
    return {os.path.basename(f)[:-5] for f in out.splitlines()} if ok else set()


class SaveGeometryDialog(QDialog):
    """ Name, parent, status and note of a new library geometry; attach results / commit options """

    def __init__(self, parent, names, default_parent, has_results):
        super().__init__(parent)
        self.setWindowTitle("Save geometry to the library and git")
        form = QFormLayout(self)
        today = datetime.date.today().isoformat()
        self.name = QLineEdit()
        self.name.setPlaceholderText("short name, e.g. P4_moved_10_0")
        form.addRow(f"Name ({today}_ is added):", self.name)
        self.parent_box = QComboBox()
        self.parent_box.addItems(["(none)"] + list(names))
        self.parent_box.setCurrentText(default_parent or "(none)")
        form.addRow("Parent geometry:", self.parent_box)
        self.status = QComboBox()
        self.status.addItems(["candidate", "milestone", "draft"])
        form.addRow("Status:", self.status)
        self.note = QLineEdit()
        self.note.setPlaceholderText("what changed, e.g. moved P4 to [10, 0]")
        form.addRow("Note:", self.note)
        self.with_results = QCheckBox("Attach the current results table (Cs, Cc, probe, ...)")
        self.with_results.setChecked(has_results)
        self.with_results.setEnabled(has_results)
        form.addRow(self.with_results)
        self.commit = QCheckBox("Commit the new file to git")
        self.commit.setChecked(True)
        form.addRow(self.commit)
        buttons = QDialogButtonBox(QDialogButtonBox.Save | QDialogButtonBox.Cancel)
        buttons.accepted.connect(self.check_accept)
        buttons.rejected.connect(self.reject)
        form.addRow(buttons)
        self.resize(560, self.sizeHint().height())

    def short_name(self):
        return self.name.text().strip().replace(' ', '_')

    def check_accept(self):
        n = self.short_name()
        if not re.fullmatch(r'[A-Za-z0-9_.+\-]+', n or ''):
            QMessageBox.warning(self, "Name", "Use letters, digits and _ . + - only.")
            return
        self.accept()


def reload_lens_modules():
    """ Re-imports the lens-model files so edits made while the window is open take effect """
    for name in LENS_MODULES:
        if name in sys.modules:
            importlib.reload(sys.modules[name])


def current(func):
    """ The latest version of a module-level function (after reload_lens_modules) """
    return None if func is None else getattr(sys.modules[func.__module__], func.__name__)


def arg_value(widget):
    """ Value passed to a generator/geometry function: a combo box's text, otherwise number(widget) """
    return widget.currentText() if isinstance(widget, QComboBox) else number(widget)


def combo_box(choices, value):
    """ QComboBox listing choices with value selected """
    box = QComboBox()
    box.addItems(choices)
    box.setCurrentText(value)
    return box


# Results table: column titles, and for each quantity (index used by set_result) its label and (column, row)
RESULT_GROUPS = ['Beam', 'Image', 'Aberrations', 'Probe']
RESULT_CELLS = [
    ('Energy (kV)', 0, 1),              # 0
    ('Lambda (pm)', 0, 2),              # 1
    ('Obj_Cs (mm)', 2, 1),           # 2
    ('Obj_Cc (mm)', 2, 2),           # 3
    ('Img_plane (mm)', 1, 1),         # 4
    ('WD (mm)', 1, 2),                  # 5
    ('Magn.', 1, 3),            # 6
    ('Img_Cs (mm)', 2, 3),            # 7
    ('Img_Cc (mm)', 2, 4),            # 8
    ('Half_angle (mrad)', 1, 5),        # 9
    ('d_source (nm)', 3, 1),            # 10
    ('d_spher (nm)', 3, 2),         # 11
    ('d_chrom (nm)', 3, 3),         # 12
    ('d_diffr (nm)', 3, 4),       # 13
    ('Probe size (nm)', 3, 5),          # 14
    ('Tot. Trans.', 0, 3),          # 15: product of the aperture factors
    ('Gauss Trans.', 0, 4),         # 16: the same for a Gaussian start beam, FWHM = start beam diameter
    ('DeMagn.', 1, 4),              # 17: 1 / Magn.
]


def gaussian_content(s):
    """ Fraction of a Gaussian start beam (FWHM = the start beam diameter, scale s = 1 at its edge) carried
        by the rays up to launch scale s: 1 - 2^(-s^2). At s = 1 nothing has been cut, so the whole beam,
        its tails beyond the FWHM included (not traced, assumed to follow the edge ray), is still there. """
    s = np.asarray(s, dtype=float)
    return np.where(s >= 1 - 1e-12, 1.0, 1.0 - 2.0 ** (-s ** 2))


class FittedTable(QTableWidget):
    """ QTableWidget whose height always equals its header plus its rows, so no empty space is left below
        the last row. It re-fits whenever Qt lays it out again: new contents, wrapped text getting taller
        or shorter as the columns are resized with the window, rows added or removed. """

    def __init__(self):
        super().__init__()
        self.setVerticalScrollBarPolicy(Qt.ScrollBarAlwaysOff)
        self.setHorizontalScrollBarPolicy(Qt.ScrollBarAlwaysOff)   # columns stretch to the width

    def updateGeometries(self):
        super().updateGeometries()
        QTimer.singleShot(0, self.fit_height)     # after Qt has sized the rows to their contents

    def fit_height(self):
        self.resizeRowsToContents()
        header = self.horizontalHeader()
        height = ((header.height() if header.isVisible() else 0) + self.verticalHeader().length()
                  + 2 * self.frameWidth())
        if height != self.height():
            self.setFixedHeight(height)


def fit_table_height(table):
    """ Re-fits a FittedTable now (it also re-fits itself on every layout change) """
    table.fit_height()


END_TIME_PATH_MM = 500.0      # End_Time is set automatically so the electron can travel this far (mm)


def tracer_speed(kv):
    """ Electron speed (mm/s) the ray tracer uses for an accelerating voltage of kv kilovolts:
        sqrt(2 e V* / m0) with the relativistically corrected potential V* = V (1 + e V / (2 m0 c^2)),
        i.e. momentum / rest mass. With the rest mass in the force law this gives the correct paths
        (bending per unit length q B / p); the tracer's time is the real time divided by gamma. """
    e, m0, c = 1.60217663e-19, 9.1093837e-31, 299792458.0
    v_acc = kv * 1e3
    v_rel = v_acc * (1.0 + e * v_acc / (2.0 * m0 * c ** 2))
    return np.sqrt(2 * v_rel * e / m0) * 1e3


def auto_end_time_ns(kv, start_ns=0.0):
    """ End_Time (ns): Start_Time plus the tracer time for END_TIME_PATH_MM at kv, rounded up to 0.01 ns """
    return start_ns + math.ceil(END_TIME_PATH_MM / tracer_speed(kv) * 1e9 * 100) / 100


class FieldSpline:
    """ A field component on the regular (r, z) grid as a cubic spline, evaluated one point at a time.
        The spline is the one RegularGridInterpolator((r, z), values, method='cubic', bounds_error=False,
        fill_value=0) builds (same knots and coefficients, so the same values to ~1e-16 T), but it is
        evaluated by FITPACK, ~10x faster per point - the ray tracer calls it ~20 000 times per trace.
        0 outside the grid. """

    def __init__(self, r, z, values):
        rgi = RegularGridInterpolator((r, z), values, method="cubic", bounds_error=False, fill_value=0.0)
        spline = getattr(rgi, '_spline', None)          # SciPy's NdBSpline (private attribute)
        if spline is not None and len(spline.t) == 2:
            t_r, t_z, coef = spline.t[0], spline.t[1], np.asarray(spline.c)
        else:                                           # same kind of spline, built here (agrees to ~1e-5 T)
            along_r = make_interp_spline(r, values, k=3, axis=0)
            along_z = make_interp_spline(z, along_r.c, k=3, axis=1)
            t_r, t_z, coef = along_r.t, along_z.t, np.moveaxis(along_z.c, 0, 1)
        self.bounds = (r[0], r[-1], z[0], z[-1])
        self._tck = (t_r, t_z, np.ascontiguousarray(coef).ravel(), 3, 3)
        try:
            self._eval = BivariateSpline._from_tck(self._tck)         # fastest; private SciPy helper
        except Exception:
            self._eval = None

    def __call__(self, r, z):
        r_lo, r_hi, z_lo, z_hi = self.bounds
        if not (r_lo <= r <= r_hi and z_lo <= z <= z_hi):
            return 0.0
        if self._eval is not None:
            return float(self._eval(r, z, grid=False))
        return float(bisplev(r, z, self._tck))


def split_gaussian(z, bmax, mu, sigma1, sigma2):
    """ Split-sigma (asymmetric) Gaussian: bmax * exp(-(z - mu)^2 / (2 sigma^2)),
        with sigma = sigma1 for z < mu and sigma2 for z >= mu (continuous, peak bmax at z = mu) """
    sigma = np.where(z < mu, sigma1, sigma2)
    return bmax * np.exp(-0.5 * ((z - mu) / sigma) ** 2)


class MplCanvas(FigureCanvas):
    def __init__(self, parent=None, width=10, height=5, dpi=100):
        self.fig = Figure(figsize=(width, height), dpi=dpi)
        super(MplCanvas, self).__init__(self.fig)
        self.ax1 = self.fig.add_subplot(111)
        self.ax2 = self.ax1.twinx()

        self.fig.tight_layout()


class SEMTab(QWidget):
    """
        One SEM column: inputs on the left, trajectory plot + results table on the right.

        lens_fields : list of (attr_name, label, default, editable) placed between the
                      beam inputs and the simulation inputs; None leaves an empty grid cell.
                      A list/tuple as editable gives a drop-down with those choices.
        generator   : PyFEMM function that writes the B-field .npy file
        gen_args    : attr names whose text is passed (in order) to generator
        data_file   : .npy file with columns [r, z, Br, Bz] read by Update Plot
        z_top       : FEMM z (mm) of the source end; plot z = z_top - z_FEMM
        z_img       : default guess for the image plane (mm, plot coordinates)
        geometry    : function returning the lens polygons [(name, 'yoke'|'coil', [[r, z], ...]), ...]
        geom_args   : attr names whose text is passed (in order) to geometry
        apertures   : default (diameter_mm, z_mm) for each aperture, in order down the column

        The left-side inputs are saved to <data_file>_inputs.json when the B field is generated.
        Update Plot restores from it the inputs the field depends on (gen_args and geom_args).
    """

    def __init__(self, lens_fields, generator, gen_args, data_file, z_top, z_img="400.0",
                 geometry=None, geom_args=(),
                 apertures=(("0.25", "50.0"), ("0.25", "100.0"), ("0.25", "150.0"), ("0.25", "200.0"), ("0.25", "200.0")),
                 library=False, thermal=None, parent=None):
        """ thermal : PyFEMM Heat Analysis for a tab without the geometry library - dict with
                      parts   {BARC_Thermal_PyFEMM polygon key: part name of this tab's geometry}
                      wire_d  coil wire diameter (mm), out_dir results folder, name shown in the plot title
                      (the BARC tab, library=True, has the analysis built in) """
        super().__init__(parent)
        # base_* are the lens-file functions; geometry / generator are what the tab uses now (apply_geometry_choice)
        self.base_generator = self.generator = generator
        self.gen_args = gen_args
        self.data_file = data_file
        self.base_geometry = self.geometry = geometry
        self.geom_args = geom_args
        self.library = library          # True: Geometry pull-down and Save Geometry to Git (geometry library)
        self.thermal = thermal          # heat-analysis setup of a non-library tab (see the docstring)
        self.geom_combo = None
        self._heat_cax = None           # colour-bar axes of the heat map, removed by the other plots
        self._heat_margins = None       # figure margins before the heat map made room for its colour bar

        self.canvas = MplCanvas(self, width=10, height=5, dpi=100)

        # Main layout for the tab splits horizontally (Left vs Right)
        tab_main_layout = QHBoxLayout(self)

        # --- LEFT SIDE LAYOUT (Controls & Inputs) ---
        left_layout = QGridLayout()
        left_layout.setColumnStretch(0, 1)
        left_layout.setHorizontalSpacing(4)
        self._left_layout = left_layout
        self._slot = 0
        self.inputs = {}        # label text -> editable widget, filled by _add_field
        self.settings_file = os.path.splitext(data_file)[0] + "_inputs.json"

        # Geometry pull-down (row 0, full width): the BARC file or a shape from the geometry library
        if library:
            self.geom_combo = QComboBox()
            self.geom_combo.setToolTip("Lens geometry: the BARC file with the inputs below, or a saved shape from "
                                       "D:/FESEM_V1/geometries (grey = not committed to git yet)")
            self.geom_combo.setSizeAdjustPolicy(QComboBox.AdjustToMinimumContentsLengthWithIcon)
            self.geom_combo.setMinimumContentsLength(24)
            refresh_btn = QPushButton("\u21bb")
            refresh_btn.setToolTip("Re-read the geometry library")
            refresh_btn.setFixedWidth(28)
            refresh_btn.clicked.connect(lambda *_: self.fill_geometry_list())
            left_layout.addWidget(QLabel("Geometry:"), 0, 0)
            left_layout.addWidget(self.geom_combo, 0, 1, 1, 2)
            left_layout.addWidget(refresh_btn, 0, 3)
            self.fill_geometry_list()
            self.inputs["Geometry:"] = self.geom_combo           # saved with the other inputs

        # Label and spin box pairs for user inputs
        self.hv = self._add_number("HV (kV):", 30)
        self.N_particles = QSpinBox(); self.N_particles.setRange(1, 100); self.N_particles.setValue(1); self.N_particles.setSingleStep(1)
        self._add_field("N_Particles:", self.N_particles)
        self.z1 = self._add_field("Obj_Plane (mm):", QLabel("0"))
        self.ang = self._add_number("Entr_Angle (mrad):", 0.1)
        self.z_img = self._add_number("Img_Plane (mm):", z_img)
        # FEMM z of the source end; read through the z_top property
        self.z_top_box = self._add_number("Z_Top_FEMM (mm):", z_top)
        self._add_field(None)

        # Lens specific inputs
        for field in lens_fields:
            if field is None:
                self._add_field(None)
                continue
            attr, label, default, editable = field
            if isinstance(editable, (list, tuple)):
                widget = self._add_field(label, combo_box(editable, default))
            elif editable:
                widget = self._add_number(label, default)
            else:
                widget = self._add_field(label, QLabel(default))
            setattr(self, attr, widget)

        if self._slot % 2:
            self._add_field(None)

        self.tstart = self._add_number("Start_Time(ns)", 0)
        self.tstop = self._add_number("End_Time(ns)", 10)
        # End_Time is not typed in: it is the time to travel END_TIME_PATH_MM at the HV speed
        self.tstop.setReadOnly(True)
        self.tstop.setButtonSymbols(QDoubleSpinBox.NoButtons)
        self.tstop.setToolTip(f"Set automatically: Start_Time + time for the electron to travel "
                              f"{END_TIME_PATH_MM:g} mm at the HV energy")
        self.hv.valueChanged.connect(self.update_end_time)
        self.tstart.valueChanged.connect(self.update_end_time)
        self.rlim = self._add_number("RLim (mm)", 4.0)
        self.bdscale = self._add_number("BD_Scaling", 25)
        self.xlim_lo = self._add_number("XLim_L (mm)", 0)
        self.xlim_hi = self._add_number("XLim_U (mm)", 400)

        # One row per aperture: diameter on the left, z position on the right
        self.aperture_fields = []
        for i, (dia, z_ap) in enumerate(apertures, 1):
            dia_field = self._add_number(f"Aper{i}_Dia(mm)", dia)
            z_field = self._add_number(f"Aper{i}_Z(mm)", z_ap)
            self.aperture_fields.append((dia_field, z_field))

        self.d_source = self._add_number("Source_Size (nm)", 50)
        self.dE = self._add_number("HV_Spread (eV)", 1.0)
#        self.Br_scale = self._add_number("Br Scale ", 1.0)
#        self.Bz_scale = self._add_number("Bz Scale", 1.0)

        # The four buttons on two rows spanning the grid, so they do not widen the narrow input columns
        buttons = QGridLayout()
        self.genBfieldbtn = QPushButton("Generate B_Field")
        self.genBfieldbtn.clicked.connect(self.genBfield)
        self.update_plot = QPushButton("Update Plot")
        self.update_plot.clicked.connect(self.def_update_plot)
        self.update_table = QPushButton("Update Table")
        self.update_table.clicked.connect(self.on_update_table)
        self.draw_geom_btn = QPushButton("Draw Geometry")
        self.draw_geom_btn.clicked.connect(self.on_draw_geometry)
        button_list = [self.genBfieldbtn, self.update_plot, self.update_table, self.draw_geom_btn]
        if library:
            self.save_geom_btn = QPushButton("Save Geometry to Git")
            self.save_geom_btn.setToolTip("Store the geometry on screen as a new version in D:/FESEM_V1/geometries "
                                          "and commit it to the git repository")
            self.save_geom_btn.clicked.connect(self.on_save_geometry)
            button_list.append(self.save_geom_btn)
        if library or thermal:
            self.heat_btn = QPushButton("PyFEMM Heat Analysis")
            self.heat_btn.setToolTip("Steady-state coil heating of the geometry on screen at the coil turns and currents "
                                     "above (BARC_Thermal_PyFEMM.py); draws the temperature map in the plot")
            self.heat_btn.clicked.connect(lambda *_: self.on_heat_analysis())
            button_list.append(self.heat_btn)
            # cooling for the heat analysis (keys of BARC_Thermal_PyFEMM.COOLING); saved with the other inputs
            self.cooling = QComboBox()
            for key, text in COOLING_CHOICES:
                self.cooling.addItem(text, key)
            self.cooling.setToolTip("Cooling used by PyFEMM Heat Analysis")
            self.inputs["Cooling:"] = self.cooling
        for k, button in enumerate(button_list):
            buttons.addWidget(button, k // 2, k % 2)
        if library or thermal:
            row = (len(button_list) + 1) // 2
            buttons.addWidget(QLabel("Cooling:"), row, 0, alignment=Qt.AlignRight)
            buttons.addWidget(self.cooling, row, 1)
        left_layout.addLayout(buttons, 30, 0, 1, 4)

        # Split-sigma asymmetric Gaussians B(z), drawn over the on-axis field (same z and B axes).
        # Each is [Bmax, mu, sigma_left, sigma_right] on two rows (B, mu / sgm1, sgm2); the digit after the
        # name numbers the Gaussian (B1, mu1, sgm11, sgm12 / B2, ... / B3, ...).
        gauss_box = QGroupBox("Asymmetric Gaussians For Reference")
        gauss_grid = QGridLayout(gauss_box)
        gauss_grid.setColumnStretch(0, 1)
        gauss_grid.setColumnStretch(2, 1)
        gauss_grid.setVerticalSpacing(2)
        self.gaussians = []         # [(Bmax, mu, sigma_left, sigma_right) widgets, ...]
        for i, (s, mu) in enumerate((("1", 100), ("2", 185), ("3", 325))):
            row = 3 * i                                 # 2 rows each + a small gap row between Gaussians
            gauss_grid.setRowMinimumHeight(row + 2, 6)
            self.gaussians.append((
                self._add_box_number(gauss_grid, row, 0, f"B{s} (T)", 0.1),
                self._add_box_number(gauss_grid, row, 2, f"mu{s} (mm)", mu),
                self._add_box_number(gauss_grid, row + 1, 0, f"sgm{s}1 (mm)", 5),
                self._add_box_number(gauss_grid, row + 1, 2, f"sgm{s}2 (mm)", 10)))
        self.plot_gauss_btn = QPushButton("Plot Gaussians")
        self.plot_gauss_btn.clicked.connect(self.on_plot_gaussian)
        gauss_grid.addWidget(self.plot_gauss_btn, 3 * len(self.gaussians), 0, 1, 4)
        self._gauss_lines = []
        left_layout.addWidget(gauss_box, 31, 0, 1, 4)

        # --- RIGHT SIDE LAYOUT (Canvas & Sub-layout) ---
        right_layout = QVBoxLayout()

        # Matplotlib Figure and Canvas
        self.toolbar = NavigationToolbar2QT(self.canvas, self)
        right_layout.addWidget(self.toolbar)
        right_layout.addWidget(self.canvas, stretch=1)

        # Sub-layout at the bottom of the right side: results table, aperture table to its right
        right_sub_hbox = QHBoxLayout()
        font = QFont("Arial", 11)  # make this larger, too small on my mac. 

        # Results: 6 rows x 4 groups - a group title on row 0 (spanning the group), then one quantity per row
        # with its name and its value in two columns (positions in RESULT_CELLS, filled by set_result)
        self.table_widget1 = FittedTable()
        self.table_widget1.setFont(font)
        self.table_widget1.setColumnCount(2 * len(RESULT_GROUPS))
        self.table_widget1.setRowCount(1 + max(row for label, col, row in RESULT_CELLS))
        for col in range(len(RESULT_GROUPS)):
            # names share the spare width; each value column is as wide as its numbers
            self.table_widget1.horizontalHeader().setSectionResizeMode(2 * col, QHeaderView.Stretch)
            self.table_widget1.horizontalHeader().setSectionResizeMode(2 * col + 1, QHeaderView.ResizeToContents)
        self.table_widget1.verticalHeader().setSectionResizeMode(QHeaderView.ResizeToContents)   # wrap long labels
        self.table_widget1.horizontalHeader().setVisible(False)   # row 0 holds the group titles
        self.table_widget1.verticalHeader().setVisible(False)     # no row numbers
        bold = QFont(font)
        bold.setBold(True)
        for col, title in enumerate(RESULT_GROUPS):
            item = QTableWidgetItem(title)
            item.setFont(bold)
            self.table_widget1.setItem(0, 2 * col, item)
            self.table_widget1.setSpan(0, 2 * col, 1, 2)
        for index in range(len(RESULT_CELLS)):
            self.set_result(index, "")
        right_sub_hbox.addWidget(self.table_widget1, stretch=1, alignment=Qt.AlignTop)

        # Transmission of each aperture: (beam area just after) / (beam area just before), from Update Plot
        self.ap_table = FittedTable()
        self.ap_table.setFont(font)
        # and from the angles: (accepted launch half-angle / arriving launch half-angle)^2
        # and for a Gaussian start beam with FWHM = the start beam diameter
        ap_headers = ['Aperture', 'Z\n(mm)', 'Aperture\nDia (mm)', 'Beam Dia\nBefore (mm)', 'Beam Dia\nAfter (mm)',
                      'Beam Edge Angle\n(mrad, +div / −conv)', 'Trans.\n(area after / before)',
                      'Trans.\n(angle accepted / arriving)²', 'Trans.\n(Gaussian beam,\nFWHM = start dia)']
        self.ap_table.setColumnCount(len(ap_headers))
        self.ap_table.setHorizontalHeaderLabels(ap_headers)
        # the app-wide font (set in __main__) overrides setFont on the header, a style sheet does not
        self.ap_table.setStyleSheet("QTableWidget, QHeaderView::section { font-family: Arial; font-size: 10pt; }")
        self.ap_table.horizontalHeader().setSectionResizeMode(QHeaderView.Stretch)
        self.ap_table.verticalHeader().setVisible(False)
        self.ap_table.verticalHeader().setSectionResizeMode(QHeaderView.ResizeToContents)
        right_sub_hbox.addWidget(self.ap_table, stretch=1, alignment=Qt.AlignTop)
        self.fill_aperture_table([])

        # Add the sub-layout to the main right layout
        right_layout.addLayout(right_sub_hbox)

        # Combine both main columns into the tab main layout
        # the inputs take only the width they need; the plot and tables get the rest
        tab_main_layout.addLayout(left_layout, stretch=0)
        left_layout.setAlignment(Qt.AlignTop)
        tab_main_layout.addLayout(right_layout, stretch=1)

        # Start from the inputs of the last generated field, if any
        if library:
            self.geom_combo.currentIndexChanged.connect(lambda *_: self.apply_geometry_choice())
        self._built = True              # apply_geometry_choice needs every input widget
        self.load_inputs()
        self.update_end_time()          # also when there is no saved-inputs file
        self.apply_geometry_choice()

    def _add_field(self, label, widget=None):
        """ Places a (label, widget) pair in the next free half-row of the left grid """
        row = 1 + self._slot // 2
        col = 2 * (self._slot % 2)
        self._slot += 1
        if label is not None:
            # long labels over two lines so they don't widen the panel (the saved-inputs key stays label)
            self._left_layout.addWidget(QLabel(textwrap.fill(label, 15)), row, col)
            self._left_layout.addWidget(widget, row, col + 1)
            if isinstance(widget, (QSpinBox, QDoubleSpinBox, QComboBox)):
                self.inputs[label] = widget
        return widget

    @property
    def z_top(self):
        """ FEMM z (mm) of the source end, from the Z_Top input; plot z = z_top - z_FEMM """
        return self.z_top_box.value()

    def _add_number(self, label, value):
        """ Places a NumberBox suited to label (see INPUT_SPECS) with initial value """
        return self._add_field(label, number_box(label, value))

    def _add_box_number(self, grid, row, col, label, value):
        """ NumberBox with its label at (row, col) of a group box's grid; saved with the other inputs """
        widget = number_box(label, value)
        grid.addWidget(QLabel(label), row, col)
        grid.addWidget(widget, row, col + 1)
        self.inputs[label] = widget
        return widget

    def on_plot_gaussian(self):
        """ Draws the split-sigma Gaussians from the group-box inputs on the Bz axis (replaces the previous ones).
            A Gaussian with Bmax = 0 is not drawn. """
        params = [tuple(w.value() for w in widgets) for widgets in self.gaussians]
        ax1, ax2 = self.canvas.ax1, self.canvas.ax2
        for line in self._gauss_lines:
            if line in ax2.lines:
                line.remove()
        self._gauss_lines = []

        shown = [(i, p) for i, p in enumerate(params) if p[0] != 0]
        if not shown:
            self.canvas.draw()
            return
        empty = not ax1.has_data() and not ax2.lines
        lo, hi = self.xlim(ax1.get_xlim() if not empty else
                           (min(mu - 5 * s1 for _, (_, mu, s1, _) in shown),
                            max(mu + 5 * s2 for _, (_, mu, _, s2) in shown)))
        #colors = ('#2a78d6', '#eb6834', '#1b9e77')
        for i, (bmax, mu, s1, s2) in shown:
            z = np.linspace(lo, hi, 4001)
            z = np.sort(np.append(z, mu)) if lo < mu < hi else z     # include the peak exactly
            name = f"Gaussian{i or ''}"
            line, = ax2.plot(z, split_gaussian(z, bmax, mu, s1, s2), color='#2a78d6', lw=1.5, ls='--',
                             label=f"{name}: Bmax {bmax:g} T, mu {mu:g} mm, sigma {s1:g} / {s2:g} mm")
            self._gauss_lines.append(line)
        if empty:
            ax1.set_xlim(lo, hi)
        b_max = max(abs(p[0]) for _, p in shown)
        b_top = max(abs(v) for v in ax2.get_ylim())
        if empty or 1.1 * b_max > b_top:                          # keep the field axis symmetric
            b_top = 1.1 * b_max
            ax2.set_ylim(-b_top, b_top)
        #ax2.legend(handles=self._gauss_lines, loc='upper right', fontsize=7)
        self.canvas.draw()

    # ------------------------------------------------------------------ inputs file

    def save_inputs(self):
        """ Writes every editable left-side input to settings_file as JSON """
        values = {label: w.currentText() if isinstance(w, QComboBox) else w.value()
                  for label, w in self.inputs.items()}
        try:
            with open(self.settings_file, 'w') as f:
                json.dump(values, f, indent=2)
        except OSError as err:
            QMessageBox.warning(self, "Could not save inputs", f"{self.settings_file}\n{err}")

    def load_inputs(self, only=None):
        """ Fills the left-side inputs from settings_file. only: set of widget ids to restore (None = all) """
        if not os.path.isfile(self.settings_file):
            return
        try:
            with open(self.settings_file) as f:
                values = json.load(f)
        except (OSError, json.JSONDecodeError) as err:
            QMessageBox.warning(self, "Could not read inputs", f"{self.settings_file}\n{err}")
            return
        for label, value in values.items():
            w = self.inputs.get(label)
            if w is None or (only is not None and id(w) not in only):
                continue
            if isinstance(w, QComboBox):
                w.setCurrentText(str(value))
            elif isinstance(w, QSpinBox):
                w.setValue(int(float(value)))
            else:
                w.setValue(float(value))
        self.update_end_time()          # a saved End_Time is replaced by the one for the loaded HV

    def update_end_time(self):
        """ Sets End_Time from HV and Start_Time (see auto_end_time_ns) """
        self.tstop.setValue(auto_end_time_ns(self.hv.value(), self.tstart.value()))

    def field_inputs(self):
        """ ids of the widgets the B-field file depends on: generator and geometry arguments """
        ids = {id(getattr(self, attr)) for attr in (*self.gen_args, *self.geom_args)}
        if self.geom_combo is not None:
            ids.add(id(self.geom_combo))            # the field also depends on which geometry was solved
        return ids

    # ------------------------------------------------------------------ B field

    def genBfield(self):

        if self.genBfieldbtn.text() == "B Field : Done!":
            self.genBfieldbtn.setText("Generate B Field")
        else:

            self.genBfieldbtn.setText("Running PyFEMM")
            self.genBfieldbtn.setEnabled(False)
            QApplication.processEvents()

            try:
                if not self.refresh_lens_code():
                    raise RuntimeError("Fix the lens model file and try again.")
                self.generator(*[arg_value(getattr(self, attr)) for attr in self.gen_args])
                self.save_inputs()
                self.genBfieldbtn.setText("B Field : Done!")
            except Exception as err:
                QMessageBox.warning(self, "B Field generation failed", str(err))
                self.genBfieldbtn.setText("Generate B Field")
            finally:
                self.genBfieldbtn.setEnabled(True)

    def load_field(self):
        """ Reads data_file and returns the gridded field and the on-axis Bz(z) """

        if not os.path.isfile(self.data_file):
            QMessageBox.warning(self, "B Field file not found",
                                f"{self.data_file} does not exist.\nClick 'Generate B Field' first.")
            return None

        d = np.load(self.data_file)
        rad = d[:, 0]
        zee = d[:, 1]
        print(f"Delta_Z = {((zee[2]-zee[1])*1e3):3.3e}")
        zee = self.z_top - zee

        # field scale factors; 1 when the Br / Bz Scale inputs are not shown
        Br_scale = self.Br_scale.value() if hasattr(self, 'Br_scale') else 1.0
        Bz_scale = self.Bz_scale.value() if hasattr(self, 'Bz_scale') else 1.0

        Brad = d[:, 2] * Br_scale
        Bzee = -d[:, 3] * Bz_scale
        m = len(np.unique(rad))
        n = len(np.unique(zee))

        Br_grid = np.zeros((m, n))
        Bz_grid = np.zeros((m, n))

        k = 0
        for j in range(n):
            for i in range(m):
                Br_grid[i, j] = Brad[k]
                Bz_grid[i, j] = Bzee[k]
                k = k + 1

        k = np.where(rad == 0)
        Z0 = zee[k[0]]
        Z0 = np.flip(Z0)
        BZ0 = Bzee[k[0]]
        BZ0 = np.flip(BZ0)
        R, Z = np.meshgrid(np.unique(rad), np.unique(zee))

        return R, Z, Br_grid, Bz_grid, Z0, BZ0

    def load_full_field(self):
        """ |B| over the whole geometry from <data_file>_full.npy (saved with the field by Generate B_Field):
            ([x_left, x_right, 0, r_max] in plot coordinates, |B| array with rows r and columns z), or None when
            the file is missing or older than data_file """
        fn = os.path.splitext(self.data_file)[0] + '_full.npy'
        if not os.path.isfile(fn) or os.path.getmtime(fn) < os.path.getmtime(self.data_file) - 120:
            return None
        d = np.load(fn)
        r_u, z_u = np.unique(d[:, 0]), np.unique(d[:, 1])
        if len(r_u) * len(z_u) != len(d):
            return None
        Bmag = np.hypot(d[:, 2], d[:, 3]).reshape(len(z_u), len(r_u)).T     # rows z outer, r inner -> (r, z)
        return [self.z_top - z_u[0], self.z_top - z_u[-1], r_u[0], r_u[-1]], Bmag

    # ------------------------------------------------------------------ drawing helpers

    def refresh_lens_code(self):
        """ Reloads the lens-model files and picks up their current geometry and generator functions.
            Returns False (after a warning) if an edited file fails to load; the previous code is kept. """
        try:
            reload_lens_modules()
        except Exception as err:
            QMessageBox.warning(self, "Lens model file has an error",
                                f"{type(err).__name__}: {err}\n\nUsing the version loaded before the edit.")
            return False
        self.base_geometry = current(self.base_geometry)
        self.base_generator = current(self.base_generator)
        self.apply_geometry_choice()
        return True

    # ------------------------------------------------------------------ geometry library

    def geometry_choice(self):
        """ Library name selected in the Geometry pull-down, or None for the BARC file (parametric) """
        if self.geom_combo is None or self.geom_combo.currentIndex() <= 0:
            return None
        return self.geom_combo.currentText()

    def fill_geometry_list(self):
        """ (Re)fills the Geometry pull-down: the BARC file, then every library geometry, newest first;
            geometries not yet committed to git are grey """
        keep = self.geom_combo.currentText()
        committed = committed_geometries()
        self.geom_combo.blockSignals(True)
        self.geom_combo.clear()
        self.geom_combo.addItem(PARAMETRIC)
        for name in sorted(geo.all_names(), reverse=True):
            self.geom_combo.addItem(name)
            i = self.geom_combo.count() - 1
            try:
                g = json.load(open(geo.path(name)))
                title, note = g.get('title', ''), g.get('note', '')     # note: Cs, WD, probe summary
                tip = f"[{g.get('status', '')}]\n" + (note if note.startswith(title) else f"{title}\n{note}")
            except Exception:
                tip = ""
            if name not in committed:
                self.geom_combo.setItemData(i, QBrush(QColor('#888888')), Qt.ForegroundRole)
                tip = "NOT COMMITTED TO GIT\n" + tip
            self.geom_combo.setItemData(i, tip.strip(), Qt.ToolTipRole)
        self.geom_combo.setCurrentText(keep if self.geom_combo.findText(keep) >= 0 else PARAMETRIC)
        self.geom_combo.blockSignals(False)
        self.apply_geometry_choice()

    def apply_geometry_choice(self):
        """ Points geometry / generator at the BARC file or at the selected library geometry. A library shape
            fixes the polygons, so the geometry inputs (PP_Gap, PP_Dia, CLGap, shifts) are shown but disabled """
        if not getattr(self, '_built', False):
            return
        name = self.geometry_choice()
        for attr in self.geom_args:
            getattr(self, attr).setEnabled(name is None)
        if name is None:
            self.geometry, self.generator = self.base_geometry, self.base_generator
            return
        try:
            g = geo.load(name)
        except Exception as err:
            QMessageBox.warning(self, "Geometry library", f"Could not load {name}:\n{err}")
            self.geom_combo.setCurrentIndex(0)
            return
        data_file = self.data_file
        self.geometry = lambda *args, _n=name: library_parts(_n)

        def generator(ncoil01, ic1, ncoil02, ic2, pp_gap=None, material='Linear', *unused, _n=name):
            return library_Brz_data(_n, data_file, ncoil01, ic1, ncoil02, ic2, material)
        self.generator = generator
        # show the library values of the (now fixed) geometry inputs and the source position
        p = g.get('params', {})
        for attr, key in (("PPGap", "pp_gap"), ("PPDia", "pp_dia")):
            if hasattr(self, attr) and p.get(key) is not None:
                getattr(self, attr).setValue(float(p[key]))
        if p.get('Z_TOP') is not None:
            self.z_top_box.setValue(float(p['Z_TOP']))

    def result_value(self, index):
        """ Number in the results table for quantity index (RESULT_CELLS), or None """
        label, col, row = RESULT_CELLS[index]
        item = self.table_widget1.item(row, 2 * col + 1)
        try:
            return float(item.text()) if item is not None and item.text().strip() else None
        except ValueError:
            return None

    def on_save_geometry(self):
        """ Saves the geometry on screen as a new library version (geometries/<date>_<name>.json), rebuilds
            geometries/index.csv and commits both files to git """
        self.refresh_lens_code()
        try:
            parts = self.geometry(*[number(getattr(self, attr)) for attr in self.geom_args])
            polys = parts_to_polys(parts)
        except Exception as err:
            QMessageBox.warning(self, "Invalid geometry", str(err))
            return
        chosen = self.geometry_choice()
        names = sorted(geo.all_names(), reverse=True)
        has_results = self.result_value(14) is not None
        dlg = SaveGeometryDialog(self, names, chosen, has_results)
        if dlg.exec_() != QDialog.Accepted:
            return
        today = datetime.date.today().isoformat()
        name = f"{today}_{dlg.short_name()}"
        if name in geo.all_names():
            QMessageBox.warning(self, "Name in use", f"{name} already exists; choose another name.")
            return
        parent = None if dlg.parent_box.currentText() == "(none)" else dlg.parent_box.currentText()

        # same polygons as an existing version?
        for other in geo.all_names():
            try:
                q = geo.load(other)['polys']
            except Exception:
                continue
            if all(len(q[k]) == len(polys[k]) and np.allclose(q[k], polys[k], atol=1e-6) for k in polys):
                if QMessageBox.question(self, "Same shape exists",
                                        f"The polygons are identical to {other}.\nSave a new version anyway?") \
                        != QMessageBox.Yes:
                    return
                break

        params = dict(geo.DEFAULT_PARAMS)
        if chosen is not None:
            params.update(geo.load(chosen).get('params', {}))
            source = f"SEM_Simulator_V2 GUI, library geometry {chosen}"
        else:
            shifts = {a: number(getattr(self, a)) for a in ("CondDr", "CondDz", "ObjDr", "ObjDz") if hasattr(self, a)}
            params.update(pp_gap=number(self.PPGap), pp_dia=number(self.PPDia), clgap=number(self.CLGap),
                          **{k.lower(): v for k, v in shifts.items()})
            source = "SEM_Simulator_V2 GUI, BARC file BARCSEM_PyFEMM_13Oct26.py (BARC_geometry)"
        params.update(N_cond=number(self.Ncoil), N_obj=number(self.Ncoil2), yoke_material=self.Material.currentText(),
                      HV_kV=self.hv.value(), Z_TOP=self.z_top)
        g = dict(name=name, date=today, parent=parent, status=dlg.status.currentText(),
                 title=dlg.note.text().strip() or name, note=dlg.note.text().strip(), source=source, params=params,
                 polys=polys, results=[])
        try:
            g['labels'] = geo.auto_labels(polys)
        except Exception as err:
            QMessageBox.warning(self, "Block labels", f"Could not place the FEMM block labels:\n{err}")
            return
        g['axis'] = geo.default_axis(polys)
        errs = geo.check(g)
        if errs:
            QMessageBox.warning(self, "Geometry check failed", "Not saved:\n" + "\n".join(errs))
            return
        if dlg.with_results.isChecked():
            aps = self.apertures()
            g['results'].append(dict(
                study="SEM_Simulator_V2 GUI", date=today,
                conditions=(f"{self.hv.value():g} kV, image plot z {self.result_value(4)}, apertures (z, r) "
                            + ", ".join(f"({z:g}, {r:g})" for z, r in aps)),
                I_cond=number(self.ic1), I_obj=number(self.ic2), z_img=self.result_value(4), WD=self.result_value(5),
                Cs=self.result_value(2), Cc=self.result_value(3), M=self.result_value(6),
                probe_nm=self.result_value(14)))
        try:
            path = geo.save(g)
            geo.cmd_index()
        except Exception as err:
            QMessageBox.warning(self, "Could not save", str(err))
            return
        msg = f"Saved {path}"
        if dlg.commit.isChecked():
            files = [os.path.relpath(path, REPO).replace('\\', '/'), 'geometries/index.csv']
            ok, out = run_git('add', '--', *files)
            if ok:
                text = f"geometry: {name}" + (f"\n\n{g['note']}" if g['note'] else "") + \
                       (f"\n\nparent: {parent}" if parent else "")
                ok, out = run_git('commit', '-m', text, '--', *files)
            msg += ("\n\nCommitted to git:\n" if ok else "\n\nGit commit FAILED:\n") + out
        self.fill_geometry_list()
        (QMessageBox.information if 'FAILED' not in msg else QMessageBox.warning)(self, "Save Geometry to Git", msg)

    def draw_geometry(self, tags=False, outline=False):
        """ Draws the FEMM yoke and coil polygons on ax1, mirrored about the optical axis.
            tags    : also label each vertex (upper half) with its tag, as in the PyFEMM files (tag_vertices.py)
            outline : outlines only, so a field map underneath (|B| in the iron) stays visible """
        if self.geometry is None:
            return
        if outline:
            style = {'yoke': dict(facecolor='none', edgecolor='0.15', alpha=1.0),
                     'coil': dict(facecolor='none', edgecolor='#7a4416', alpha=1.0, ls='--')}
        else:
            style = {'yoke': dict(facecolor='0.55', edgecolor='0.25', alpha=0.5),
                     'coil': dict(facecolor='#c87533', edgecolor='#7a4416', alpha=0.5)}
        ax = self.canvas.ax1
        parts = self.geometry(*[number(getattr(self, attr)) for attr in self.geom_args])
        for part_no, (name, kind, pts) in enumerate(parts, 1):
            pts = np.asarray(pts, dtype=float)
            z_plot = self.z_top - pts[:, 1]
            for sign in (1, -1):
                ax.add_patch(Polygon(np.column_stack([z_plot, sign * pts[:, 0]]), closed=True,
                                     lw=0.8, zorder=1, **style[kind]))
            if tags:
                ax.plot(z_plot, pts[:, 0], ls='none', marker='o', ms=2, color=style[kind]['edgecolor'], zorder=5)
                for i, (z, r) in enumerate(zip(z_plot, pts[:, 0])):
                    ax.annotate(vertex_tag(i, part_no), (z, r), xytext=(2, 2), textcoords='offset points',
                                fontsize=6, color=style[kind]['edgecolor'], zorder=6, annotation_clip=True)

    def lens_paths(self):
        """ Yoke and coil outlines as Paths in plot coordinates (z, r) - what the beam cannot pass through """
        if self.geometry is None:
            return []
        parts = self.geometry(*[number(getattr(self, attr)) for attr in self.geom_args])
        return [Path(np.column_stack([self.z_top - np.asarray(pts, float)[:, 1], np.asarray(pts, float)[:, 0]]))
                for name, kind, pts in parts]

    def apertures(self):
        """ [(z_mm, radius_mm), ...] for every aperture, sorted down the column """
        return sorted((z_field.value(), 0.5 * dia_field.value())
                      for dia_field, z_field in self.aperture_fields)

    def draw_apertures(self, r_max):
        """ Draws each aperture as a plate from its bore radius out to r_max, both sides of the axis """
        ax = self.canvas.ax1
        for i, (dia_field, z_field) in enumerate(self.aperture_fields, 1):
            z_ap, r_ap = z_field.value(), 0.5 * dia_field.value()
            for sign in (1, -1):
                ax.plot([z_ap, z_ap], [sign * r_ap, sign * 6], color='k', lw=3,
                        solid_capstyle='butt', zorder=4)
            #ax.text(z_ap, 1.0, f"Ap{i}\n\u00f8{2 * r_ap:g}", transform=ax.get_xaxis_transform(),ha='center', va='bottom', fontsize=7)

    def xlim(self, default):
        """ Plot z-range from the XLim inputs (mm); default (lower, upper) when upper <= lower """
        lo, hi = self.xlim_lo.value(), self.xlim_hi.value()
        return (lo, hi) if hi > lo else default

    def on_draw_geometry(self):
        """ Draws only the lens geometry and the apertures, to scale, from the current inputs (no field needed) """
        if self.geometry is None:
            QMessageBox.information(self, "No geometry", "This tab has no lens geometry function.")
            return
        self.refresh_lens_code()                # edits to the lens files show without restarting
        self.remove_heat_colorbar()
        ax = self.canvas.ax1
        ax.clear()
        self.canvas.ax2.clear()
        self.canvas.ax2.set_yticks([])          # no on-axis field in this view

        try:
            self.draw_geometry(tags=True)
        except ValueError as err:               # e.g. a pole piece gap the geometry cannot take
            QMessageBox.warning(self, "Invalid geometry input", str(err))
            return
        self.draw_apertures(r_max=4)
        ax.axhline(0, color='k', lw=0.8, ls='-.')       # optical axis

        ax.relim()
        ax.autoscale_view()
        ax.set_xlim(self.xlim(ax.get_xlim()))
        ax.set_aspect('equal', adjustable='datalim')    # true proportions; 'datalim' because ax1 has a twin
        ax.grid(True)
        ax.set_title("Lens geometry", fontsize=8)
        ax.set_xlabel('Z-Axis(mm)', fontsize=10, color='blue')
        ax.set_ylabel('Radius(mm)', fontsize=10, color='blue')
        self.canvas.draw()

    # ------------------------------------------------------------------ heat analysis

    def remove_heat_colorbar(self):
        """ Removes the heat map's colour bar (it sits outside ax1, so clearing ax1 does not remove it) """
        if self._heat_cax is not None:
            try:
                self._heat_cax.remove()
            except (ValueError, AttributeError, KeyError):
                pass
            self._heat_cax = None
        if self._heat_margins is not None:      # margins of the other plots
            left, right, top, bottom = self._heat_margins
            self.canvas.fig.subplots_adjust(left=left, right=right, top=top, bottom=bottom)
            self._heat_margins = None

    def add_side_colorbar(self, im, label, pad=0.01, **kw):
        """ Colour bar for image im to the right of the plot (pad: gap in axes widths, room for ax2's ticks); the
            figure's right and top margins make room for it until remove_heat_colorbar """
        self.remove_heat_colorbar()
        sp = self.canvas.fig.subplotpars
        self._heat_margins = (sp.left, sp.right, sp.top, sp.bottom)
        self.canvas.fig.subplots_adjust(left=max(sp.left, 0.06), right=min(sp.right, 0.92 - pad), top=min(sp.top, 0.9))
        self._heat_cax = self.canvas.ax1.inset_axes([1.0 + pad, 0.0, 0.012, 1.0])
        self.canvas.fig.colorbar(im, cax=self._heat_cax, label=label, **kw)

    def on_heat_analysis(self):
        """ Steady-state coil heating (BARC_Thermal_PyFEMM.run) of the geometry on screen - the BARC file with the
            inputs, the library shape, or (tabs with a thermal setup, e.g. Hitachi) the tab's geometry file - at
            the coil turns, currents and yoke material above, with the Cooling pull-down; draws the temperature
            map. Results: BARC_Thermal_results.json and BARC_Thermal_map.npy in THERMAL_DIR (BARC) or the tab's
            thermal out_dir """
        if not self.refresh_lens_code():
            return
        TH = sys.modules['BARC_Thermal_PyFEMM']
        name = self.geometry_choice()
        out_dir = THERMAL_DIR
        try:
            if self.thermal:                    # tab without the library (e.g. Hitachi): its geometry file
                parts = {part: pts for part, kind, pts in
                         self.geometry(*[number(getattr(self, a)) for a in self.geom_args])}
                polys = {key: [[float(r), float(z)] for r, z in parts[part]]
                         for key, part in self.thermal['parts'].items()}
                labels, topology, wire = None, None, self.thermal['wire_d']
                name, out_dir = self.thermal['name'], self.thermal['out_dir']
            elif name is None:
                polys = parts_to_polys(self.geometry(*[number(getattr(self, a)) for a in self.geom_args]))
                labels, topology, wire = None, None, TH.WIRE_D
            else:
                g = geo.load(name)
                polys, labels, topology = g['polys'], g['labels'], g.get('thermal_topology')
                wire = float(g.get('params', {}).get('coil_wire_mm', TH.WIRE_D))
        except ValueError as err:
            QMessageBox.warning(self, "Invalid geometry input", str(err))
            return
        args = (number(self.Ncoil), number(self.ic1), number(self.Ncoil2), number(self.ic2),
                self.Material.currentText())
        print(f"PyFEMM heat analysis: {name or PARAMETRIC}, cond {args[0]:g} t x {args[1]:g} A, "
              f"obj {args[2]:g} t x {args[3]:g} A, {args[4]}, cooling {self.cooling.currentData()}")
        QApplication.setOverrideCursor(Qt.WaitCursor)
        try:
            os.makedirs(out_dir, exist_ok=True)
            summary, grid = TH.run(polys, *args, wire_d=wire, labels=labels, topology=topology, out_dir=out_dir,
                                   cooling=self.cooling.currentData())
        except Exception as err:
            QApplication.restoreOverrideCursor()
            QMessageBox.warning(self, "PyFEMM Heat Analysis", f"{type(err).__name__}: {err}")
            return
        QApplication.restoreOverrideCursor()
        self.plot_heat_map(summary, grid, name or PARAMETRIC, topology is None)

    def plot_heat_map(self, S, d, name, auto_faces):
        """ Temperature map (both sides of the axis, plot coordinates z = z_top - z_FEMM), lens outlines and the
            convection-cooled faces; coil powers and temperatures in the title """
        TH = sys.modules['BARC_Thermal_PyFEMM']
        r_ax, z_ax, T, Fr, Fz = TH.to_image(d, S['grid_step'])
        ax, ax2 = self.canvas.ax1, self.canvas.ax2
        self.remove_heat_colorbar()
        ax.clear()
        ax2.clear()
        ax2.set_yticks([])                      # no on-axis field in this view
        x = self.z_top - z_ax
        y = np.r_[-r_ax[:0:-1], r_ax]           # mirrored about the axis (r = 0 once)
        img = np.hstack([T[:, :0:-1], T]).T     # rows r, columns z
        im = ax.pcolormesh(x, y, img, cmap='inferno', shading='auto', zorder=0)
        if np.isfinite(img).sum() > 10 and np.nanmax(img) - np.nanmin(img) > 0.1:
            ax.contour(x, y, img, levels=10, colors='white', linewidths=0.3, alpha=0.6, zorder=1)
        P = S['polys']
        for pts in P.values():
            p = np.asarray(pts + pts[:1], float)
            for sign in (1, -1):
                ax.plot(self.z_top - p[:, 1], sign * p[:, 0], color='0.85', lw=0.7, zorder=2)
        inp = S['inputs']
        cooling = inp.get('cooling', 'air')
        jacket = cooling in ('jacket', 'both')
        faces = (('#00c853', S['topology']['conv'],             # outer faces: water jacket or natural convection
                  f"water jacket: h = {inp['h_water']:g} W/m\u00b2K to {inp['T_water']:g} \u00b0C") if jacket else
                 ('#2a9df4', S['topology']['conv'],
                  f"air cooled: convection to {inp['T_amb']:g} \u00b0C, h = {inp['h_conv']:g} W/m\u00b2K"),)
        if S.get('sleeve_faces'):
            faces += (('#00e5ff', S['sleeve_faces'], f"water sleeve on coil outer face at {inp['T_sleeve']:g} \u00b0C"),)
        for color, segs, text in faces:
            for k, i in segs:
                a, b = P[k][i], P[k][(i + 1) % len(P[k])]
                for sign in (1, -1):
                    ax.plot([self.z_top - a[1], self.z_top - b[1]], [sign * a[0], sign * b[0]], color=color, lw=2.2,
                            solid_capstyle='butt', zorder=3)
            ax.plot([], [], color=color, lw=2.2, label=text)
        ax.plot([], [], ls='none', label="outer faces " + ("found from the shape" if auto_faces else
                                                           "from the geometry file"))
        ax.legend(loc='upper right', fontsize=7, framealpha=0.85)
        ax.axhline(0, color='w', lw=0.6, ls='-.', zorder=2)
        ax.set_xlim(self.xlim((x.min(), x.max())))
        ax.set_aspect('equal', adjustable='datalim')
        self.add_side_colorbar(im, 'Temperature (\u00b0C)')
        reg, Pw = S['regions'], S['P_W']

        def coil(region, n, i, p):
            r = reg[region]
            return (f"{n:g} t \u00d7 {i:g} A \u2192 {p:.1f} W, coil {r['T_avg']:.1f} \u00b0C avg / "
                    f"{r.get('T_max', r['T_avg']):.1f} \u00b0C max")
        warn = "" if S['converged'] else "   NOT CONVERGED (thermal runaway?)"
        # FEMM gives the conductor heat flow as negative when heat leaves the model through it
        q = f", sleeves remove {abs(S['Q_sleeve_W']):.1f} W" if S.get('Q_sleeve_W') is not None else ""
        ax.set_title(f"PyFEMM heat analysis - {name} - {dict(COOLING_CHOICES).get(cooling, cooling)}{q}{warn}\n"
                     f"Condenser {coil('Condenser coil', inp['N_cond'], inp['I_cond'], Pw[0])}   |   "
                     f"Objective {coil('Objective coil', inp['N_obj'], inp['I_obj'], Pw[1])}", fontsize=8)
        ax.set_xlabel('Z-Axis(mm)', fontsize=10, color='blue')
        ax.set_ylabel('Radius(mm)', fontsize=10, color='blue')
        self.canvas.draw()

    # ------------------------------------------------------------------ table

    def on_update_table(self):
        field = self.load_field()
        if field is None:
            return
        Z0, BZ0 = field[4], field[5]
        V_acc = self.hv.value() * 1e3
        self.def_update_table(z_array=Z0 * 1e-3, B_array=BZ0, Vacc=V_acc)

    def def_update_table(self, z_array, B_array, Vacc, r0=0, ang00=1):
        """
            First-order properties, third-order Cs and Cc, and probe size of the column.
            z_array : axial positions [m] (plot coordinates, increasing from the source)
            B_array : on-axis Bz(z) [T]
            Vacc    : accelerating voltage [V]
            Returns object-side [Cs, Cc] in metres.
        """
        e = 1.602176634e-19  # Electron charge (C)
        m = 9.1093837e-31    # Electron mass (kg)
        h = 6.62607015e-34   # Planck constant (J*s)
        c = 299792458.0      # speed of light (m/s)

        V_rel = Vacc * (1 + e * Vacc / (2 * m * c ** 2))
        k_mag = e / (8.0 * m * V_rel)

        order = np.argsort(z_array)
        z_array, B_array = z_array[order], B_array[order]
        B_func = interp1d(z_array, B_array, kind='cubic', bounds_error=False, fill_value=0.0)

        # Paraxial (Glaser) ray equation in the rotating frame: r'' + k B^2 r = 0
        def paraxial_ode(z, s):
            return [s[1], -k_mag * B_func(z) ** 2 * s[0]]

        z_obj = number(self.z1) * 1e-3
        # start at the object plane even when the field map starts further down (B_func is 0 outside the map)
        z = np.linspace(z_obj, z_array[-1], 20001)
        # max_step: in a field-free stretch the error estimate is zero, so without a cap the solver can step
        # straight over a narrow lens (e.g. a sigma = 3 mm Gaussian). 0.25 mm resolves fields down to
        # sigma ~ 0.5 mm and costs no more than the uncapped solve on the FEMM fields.
        sol_h = solve_ivp(paraxial_ode, [z[0], z[-1]], [0, 1], t_eval=z, rtol=1e-10, atol=1e-14,
                          max_step=2.5e-4)  # axial ray
        h_ray, h_prime = sol_h.y

        # Gaussian image planes = zero crossings of h; take the one nearest the user's guess
        idx = np.where(np.diff(np.sign(h_ray[1:])) != 0)[0] + 1
        if len(idx) == 0:
            self.mark_image_plane(None)
            QMessageBox.warning(self, "No image", "The axial ray never crosses the axis - lens too weak.")
            return [np.nan, np.nan]
        z_cross = z[idx] - h_ray[idx] * (z[idx + 1] - z[idx]) / (h_ray[idx + 1] - h_ray[idx])
        j = np.argmin(np.abs(z_cross - self.z_img.value() * 1e-3))
        z_i = z_cross[j]
        # Wronskian of the field ray g (g=1, g'=0 at the object) and h: g h' - g' h = 1 everywhere, so at
        # the image (h = 0) M = g = 1/h'. Interpolating g there instead loses M to rounding error when
        # the condensers demagnify strongly, because g and h are then nearly proportional.
        M = 1 / np.interp(z_i, z, h_prime)

        # Aberration integrals from object plane to image plane
        s = z <= z_i
        z_int, h_int, hp_int = z[s], h_ray[s], h_prime[s]
        B_int = B_func(z_int)
        dB_dz = np.gradient(B_int, z_int)

        integrand_Cs = (3 * e / (m * V_rel)) * B_int ** 4 * h_int ** 4 \
                       + 8 * dB_dz ** 2 * h_int ** 4 \
                       - 8 * B_int ** 2 * h_int ** 2 * hp_int ** 2
        Cs = e / (128 * m * V_rel) * simpson(integrand_Cs, x=z_int)
        Cc = k_mag * simpson(B_int ** 2 * h_int ** 2, x=z_int)
        Cs_img = Cs * M ** 4
        Cc_img = Cc * M ** 2

        lam = h * 1e12 / np.sqrt(2 * m * e * V_rel)   # de Broglie wavelength (pm)

        # Object-side half-angle: entrance angle, limited by every aperture between object and image.
        # The axial ray h leaves the object with unit slope, so a ray at angle a has radius a*|h| at the aperture.
        alpha_o = self.ang.value() * 1e-3
        for z_ap, r_ap in self.apertures():
            z_ap, r_ap = z_ap * 1e-3, r_ap * 1e-3
            if z[0] < z_ap < z_i:
                h_ap = abs(np.interp(z_ap, z, h_ray))
                if h_ap > 0:
                    alpha_o = min(alpha_o, r_ap / h_ap)
        alpha_i = alpha_o * abs(np.interp(z_i, z, h_prime))      # = alpha_o / |M|

        # Probe diameter at the image plane: contributions added in quadrature
        d0 = self.d_source.value() * 1e-9
        eps = e / (2 * m * c ** 2)
        delta = self.dE.value() / Vacc * (1 + 2 * eps * Vacc) / (1 + eps * Vacc)   # dV*/V*
        d_g = abs(M) * d0                          # demagnified source
        d_s = 0.5 * Cs_img * alpha_i ** 3          # spherical, disc of least confusion
        d_c = Cc_img * alpha_i * delta             # chromatic
        d_d = 1.22 * lam * 1e-12 / alpha_i         # diffraction (lam is in pm)
        d_p = np.sqrt(d_g ** 2 + d_s ** 2 + d_c ** 2 + d_d ** 2)

        print(f"z_i = {z_i * 1e3:.2f} mm, M = {M:.4g}, Cs = {Cs * 1e3:.4g} mm, Cc = {Cc * 1e3:.4g} mm (object side)")
        print(f"alpha_i = {alpha_i * 1e3:.3f} mrad | d_g = {d_g * 1e9:.2f} nm, d_s = {d_s * 1e9:.2f} nm, "
              f"d_c = {d_c * 1e9:.2f} nm, d_d = {d_d * 1e9:.2f} nm -> d_p = {d_p * 1e9:.2f} nm")

        self.set_result(0, f"{Vacc * 1e-3:.2f}")
        self.set_result(1, f"{lam:.2f}")
        self.set_result(2, f"{Cs * 1e3:.3e}")
        self.set_result(3, f"{Cc * 1e3:.3e}")
        self.set_result(4, f"{z_i * 1e3:.2f}")
        z_pole = self.lower_pole_z()
        wd = "n/a" if z_pole is None else f"{z_i * 1e3 - z_pole:.2f}"
        self.set_result(5, wd)
        self.set_result(6, f"{M:.4e}")
        self.set_result(17, f"{1 / M:.5g}" if M else "n/a")     # demagnification = 1 / M
        self.set_result(7, f"{Cs_img * 1e3:.3f}")
        self.set_result(8, f"{Cc_img * 1e3:.3f}")
        self.set_result(9, f"{alpha_i * 1e3:.3f}")
        for col, d in enumerate((d_g, d_s, d_c, d_d, d_p), 10):    # probe contributions and total (nm)
            self.set_result(col, f"{d * 1e9:.2f}")
        self.mark_image_plane(z_i * 1e3)
        return [Cs, Cc]

    def set_result(self, index, text):
        """ Writes quantity index (see RESULT_CELLS) into the results table: its name, and text in the
            value column to the right of it """
        label, col, row = RESULT_CELLS[index]
        self.table_widget1.setItem(row, 2 * col, QTableWidgetItem(label))
        value = QTableWidgetItem(text)
        value.setTextAlignment(Qt.AlignRight | Qt.AlignVCenter)
        self.table_widget1.setItem(row, 2 * col + 1, value)

    def fill_aperture_table(self, ap_stats):
        """ Fills the aperture table and returns the beam transmissivity (angle product, iron/mirror included)
            for the uniform start beam and for a Gaussian one, (uniform, gaussian) - (None, None) if no data.
            ap_stats : one (radii, lens_cuts) per particle.
                       radii : one entry per aperture (in self.apertures() order): (beam radius just before,
                       just after (mm), edge slope dr/dz there (rad), launch scale arriving, launch scale
                       passed), or None if the beam ended before it.
                       lens_cuts : (scale in, scale out) wherever wider rays were stopped by the lens iron or
                       turned back by the field (between apertures, so in no aperture's row).
            The products include the lens cuts, so the angle product equals the transmission in the plot title.
            Three transmissions per aperture:
              area  : (r_after / r_before)^2 - a uniformly filled disc at the aperture
              angle : (s_after / s_before)^2 - the launch scale s multiplies the start angle (and position),
                      so this is (accepted half-angle / arriving half-angle)^2 at the source: the fraction
                      of the rays reaching the aperture that pass it. Equal to 'area' while r is
                      proportional to s (paraxial); they differ where aberrations make r non-linear in s.
              gauss : C(s_after) / C(s_before), C = gaussian_content - the same rays, for a Gaussian start
                      beam (in position and angle, as they are scaled together) with FWHM = start diameter.
                      The first aperture that clips also removes the tails beyond the FWHM. """
        apertures = self.apertures()
        # name each row after its input (Aperture1, ...); apertures() is in z order, the beam's order
        order = sorted(range(len(self.aperture_fields)),
                       key=lambda i: (self.aperture_fields[i][1].value(), 0.5 * self.aperture_fields[i][0].value()))
        rows = [f"Aperture{i + 1}" for i in order] + ["Lens iron / mirror", "All (product)"]
        table = self.ap_table
        table.setRowCount(len(rows))
        for row, name in enumerate(rows):
            for col in range(table.columnCount()):
                table.setItem(row, col, QTableWidgetItem(name if col == 0 else ""))
        if not ap_stats:
            fit_table_height(table)
            return None, None

        # mean over the particles (Update Plot traces one beam edge per particle)
        stat = lambda j: np.array([[np.nan if s is None else s[j] for s in radii] for radii, _ in ap_stats],
                                  dtype=float)
        before, after, slope, s_before, s_after = (stat(j) for j in range(5))
        C = gaussian_content
        # iron / mirror cuts per particle: uniform (s_out / s_in)^2, Gaussian C(s_out) / C(s_in)
        loss = np.array([np.prod([(b / a) ** 2 if a > 0 else 1.0 for a, b in cuts]) for _, cuts in ap_stats])
        loss_g = np.array([np.prod([C(b) / C(a) if a > 0 else 1.0 for a, b in cuts]) for _, cuts in ap_stats])
        with np.errstate(invalid='ignore', divide='ignore'):
            T = np.where(before > 0, (after / before) ** 2, 1.0)            # area ratio pi r_a^2 / pi r_b^2
            T_ang = np.where(s_before > 0, (s_after / s_before) ** 2, 1.0)  # launch solid-angle ratio
            T_g = np.where(s_before > 0, C(s_after) / C(s_before), 1.0)    # Gaussian start beam
        for t in (T, T_ang, T_g):
            t[np.isnan(before)] = np.nan
        missed = [rows[k] for k in range(len(apertures)) if np.all(np.isnan(T[:, k]))]
        reached = len(missed) < len(apertures)
        totals = [float(np.mean(np.nanprod(t, axis=1) * l)) if reached else None
                  for t, l in ((T, loss), (T_ang, loss), (T_g, loss_g))]

        for k, (z_ap, r_ap) in enumerate(apertures):
            cells = [f"{z_ap:g}", f"{2 * r_ap:g}"]
            if rows[k] in missed:
                cells += ["beam ended before", "", "", "n/a", "n/a", "n/a"]
            else:
                cells += [f"{2 * np.nanmean(before[:, k]):.4g}", f"{2 * np.nanmean(after[:, k]):.4g}",
                          f"{1e3 * np.nanmean(slope[:, k]):+.4g}",
                          *(f"{np.nanmean(t[:, k]):.4e}" for t in (T, T_ang, T_g))]
            for col, text in enumerate(cells, 1):
                table.setItem(k, col, QTableWidgetItem(text))
        for col, l in ((6, loss), (7, loss), (8, loss_g)):
            table.setItem(len(apertures), col, QTableWidgetItem(f"{np.mean(l):.4e}"))
        note = f" (without {', '.join(missed)})" if missed else ""
        for col, total in enumerate(totals, 6):
            table.setItem(len(apertures) + 1, col, QTableWidgetItem("n/a" if total is None else f"{total:.4e}{note}"))
        fit_table_height(table)
        return totals[1], totals[2]     # fractions of the launched beam reaching the end (title = uniform)

    def lower_pole_z(self):
        """ Plot z (mm) of the objective's lower pole piece surface - the last objective iron the beam passes
            (largest plot z of the 'Objective ... yoke' part). None if the tab has no geometry. """
        if self.geometry is None:
            return None
        try:
            parts = self.geometry(*[number(getattr(self, attr)) for attr in self.geom_args])
        except ValueError:
            return None
        yokes = [pts for name, kind, pts in parts if kind == 'yoke']
        objective = [pts for name, kind, pts in parts if kind == 'yoke' and 'objective' in name.lower()]
        candidates = objective or yokes[-1:]       # no part named Objective: the last yoke in the column
        if not candidates:
            return None
        return self.z_top - np.asarray(candidates[0], dtype=float)[:, 1].min()

    def mark_image_plane(self, z_mm):
        """ Draws a vertical line and label at the Gaussian image plane z_mm (plot coordinates);
            replaces the previous mark. z_mm=None only removes it. """
        ax = self.canvas.ax1
        for artist in getattr(self, '_image_mark', ()):
            if artist.axes is ax and (artist in ax.lines or artist in ax.texts):   # not already cleared
                artist.remove()
        self._image_mark = ()
        if z_mm is not None:
            line = ax.axvline(z_mm, color='green', lw=1.2, ls='--', zorder=5)
            label = ax.text(z_mm, 0.02, f" image {z_mm:.2f} mm", transform=ax.get_xaxis_transform(),
                            color='green', fontsize=7, ha='left', va='bottom', zorder=5)
            self._image_mark = (line, label)
        self.canvas.draw_idle()

    # ------------------------------------------------------------------ plot

    def def_update_plot(self):

        self.load_inputs(only=self.field_inputs())   # use self.load_inputs() to restore every input
        self.refresh_lens_code()                     # draw and clip with the current geometry

        field = self.load_field()
        if field is None:
            return
        R, Z, Br_grid, Bz_grid, Z0, BZ0 = field

        q_charge = 1.60217663e-19  # Electron charge (Coulombs)
        e_mass = 9.1093837e-31  # Electron mass (kg)
        c = 299792458.0
        V_acc = self.hv.value() * 1e3
        self.v_mag = tracer_speed(self.hv.value())     # mm/s
        self.update_end_time()                         # End_Time follows HV (and Start_Time)

        # Extract unique axes values for standard regular grid interpolation
        unique_r = np.unique(R)
        unique_z = np.unique(Z)

        # Field interpolation: cubic splines on the grid, evaluated one point at a time (see FieldSpline)
        field_Br = FieldSpline(unique_r, unique_z, np.fliplr(Br_grid))
        field_Bz = FieldSpline(unique_r, unique_z, np.fliplr(Bz_grid))
        q_over_m = -q_charge / e_mass

        def lorentz_equations(t, state):
            """
            State vector: [x, y, z, vx, vy, vz]
            Returns derivatives: [vx, vy, vz, ax, ay, az]
            Plain floats throughout: this runs ~20 000 times per trace, so small numpy arrays
            (and np.cross) would cost more than the arithmetic.
            """
            x, y, z, vx, vy, vz = state
            r = math.hypot(x, y)            # cylindrical radius of the 3D position
            if r < 1e-9:                    # on the optical axis: Br = 0 (and no division by r)
                Bx = By = 0.0
                Bz = field_Bz(0.0, z)
            else:
                Br = field_Br(r, z)
                Bx, By = Br * x / r, Br * y / r
                Bz = field_Bz(r, z)
            # Lorentz force F = q v x B, components written out
            return [vx, vy, vz,
                    q_over_m * (vy * Bz - vz * By),
                    q_over_m * (vz * Bx - vx * Bz),
                    q_over_m * (vx * By - vy * Bx)]

        N = int(self.N_particles.value())
        rlim = self.rlim.value()

        self.remove_heat_colorbar()
        self.canvas.ax2.clear()
        self.canvas.ax1.clear()

        # |B| = sqrt(Br^2 + Bz^2) map, mirrored below the axis; aspect='auto' so set_ylim(RLim) is respected.
        # Over the whole geometry (yokes and poles: iron saturation) when Generate B_Field saved <data>_full.npy,
        # otherwise over the beam-region field of data_file only
        full = self.load_full_field()
        if full is not None:
            extent, Bmag = full
        else:
            Bmag = np.fliplr(np.hypot(Br_grid, Bz_grid))
            extent = [Z.min(), Z.max(), R.min(), R.max()]
        x0, x1, r0, r1 = extent
        cmap, norm = b_band_colormap()          # stepped colours, warning bands near saturation
        im = self.canvas.ax1.imshow(Bmag, extent=[x0, x1, r0, r1], origin='lower', cmap=cmap, norm=norm,
                                    aspect='auto', interpolation='nearest', zorder=0)
        self.canvas.ax1.imshow(Bmag, extent=[x0, x1, -r0, -r1], origin='lower', cmap=cmap, norm=norm,
                               aspect='auto', interpolation='nearest', zorder=0)
        self.add_side_colorbar(im, '|B| (T)' + ('' if full is not None else '  (beam region only)'), pad=0.07,
                               extend='max', ticks=B_BAND_EDGES)
        self.canvas.ax1.grid(True)
        self.draw_geometry(outline=True)          # outlines: |B| inside the iron stays visible
        self.draw_apertures(r_max=max(R.max(), 10 * rlim))

        transmission = []
        ap_stats = []           # per particle: ([per-aperture stats or None], [(scale in, out) iron/mirror cuts])
        left_map = False
        stops = {'mirror': [], 'iron': []}      # z (mm) where wider rays were stopped, by cause
        lens = self.lens_paths()

        # Each trace stops once the ray is past everything that uses it - the field map (no field beyond),
        # the last aperture, the image-plane guess and the plot's right edge - instead of flying on in a
        # straight line until End_Time (at 30 kV, 20 ns is ~2 m, five times the column)
        z_end = 1.0 + max(Z.max(), self.xlim((Z.min(), Z.max()))[1], self.z_img.value(),
                          *(z_ap for z_ap, r_ap in self.apertures()))

        def past_end(t, state):
            return state[2] - z_end
        past_end.terminal = True
        past_end.direction = 1

        for i in range(N):
            x_pos = (random.uniform(0, 2) - 1) / self.bdscale.value()
            y_pos = (random.uniform(0, 2) - 1) / self.bdscale.value()
            r0 = np.sqrt(x_pos ** 2 + y_pos ** 2)
            z_pos = number(self.z1)

            ang00 = self.ang.value() * 1e-3
            ux, uy = (x_pos / r0, y_pos / r0) if r0 > 0 else (1.0, 0.0)
            t_span = [self.tstart.value() * 1e-9, self.tstop.value() * 1e-9]

            def trace(scale):
                """ Traces the ray started with scale x (initial position, initial angle).
                    Returns z, r in mm up to where the ray stops, and why: None (reached the end),
                    'mirror' (turned back by the field) or 'iron' (ran into a lens part) """
                ang = scale * ang00
                initial_state = [scale * x_pos, scale * y_pos, z_pos,
                                 self.v_mag * np.sin(ang) * ux, self.v_mag * np.sin(ang) * uy,
                                 self.v_mag * np.cos(ang)]     # (mm, mm, mm, mm/s, mm/s, mm/s)
                sol = solve_ivp(lorentz_equations, t_span, initial_state, method='RK45', max_step=5e-12,
                                events=past_end)
                z, r = sol.y[2], np.sqrt(sol.y[0] ** 2 + sol.y[1] ** 2)
                # A ray too far off axis for the field at this energy is turned back (magnetic mirror,
                # Busch's theorem). Keep it only while it moves down the column, so z is increasing
                # (np.interp and the aperture checks below need that).
                stop = None
                back = np.flatnonzero(np.diff(z) <= 0)
                if back.size:
                    z, r, stop = z[:back[0] + 1], r[:back[0] + 1], 'mirror'
                # The ray ends where it first enters the yoke or a coil (solver points and the midpoints
                # between them, so a thin pole lip is not stepped over)
                if lens and z.size > 1:
                    zm, rm = np.empty(2 * z.size - 1), np.empty(2 * z.size - 1)
                    zm[0::2], rm[0::2] = z, r
                    zm[1::2], rm[1::2] = 0.5 * (z[1:] + z[:-1]), 0.5 * (r[1:] + r[:-1])
                    pts = np.column_stack([zm, rm])
                    hit = np.flatnonzero(np.any([p.contains_points(pts) for p in lens], axis=0))
                    if hit.size:
                        n = max(hit[0] // 2, 1)
                        z, r, stop = z[:n], r[:n], 'iron'
                return z, r, stop

            # Trim the beam aperture by aperture, in order down the column. After each aperture that is
            # narrower than the beam, the beam edge is the ray started with its position and angle scaled
            # down until it just fits through that aperture (and so through every one before it).
            # Each edge ray is traced again rather than scaling a trajectory, so it sees the real field
            # even where the wider beam has left the field map.
            # Rays stopped on the way (turned back by the field, or run into the iron - see trace) are
            # removed the same way: the edge becomes the widest ray, found by bisection, that still gets
            # past the next aperture (or to the end).
            # pieces: (z_from, z, r) - the beam edge from z_from until the next trimming point
            def fit_through(z_target, scale):
                """ Largest scale <= scale whose ray is not stopped before z_target """
                lo, hi = 0.0, scale
                for _ in range(8):
                    mid = 0.5 * (lo + hi)
                    z, r, why = trace(mid)
                    if why and z[-1] < z_target:
                        hi = mid
                    else:
                        lo = mid
                return lo

            scale, (z_s, r_s, stop) = 1.0, trace(1.0)
            pieces = [(-np.inf, z_s, r_s)]
            radii = []          # per aperture: beam edge radius (mm) just before and just after it, ...
            lens_cuts = []      # (scale in, scale out) where rays were stopped by the iron or the mirror effect
            for z_ap, r_ap in [*self.apertures(), (np.inf, None)]:
                if stop and z_s[-1] < z_ap:         # wider rays stopped before this aperture
                    z_stop = z_s[-1]
                    stops[stop].append(z_stop)
                    scale_in = scale
                    scale = fit_through(z_ap, scale)
                    lens_cuts.append((scale_in, scale))
                    z_s, r_s, stop = trace(scale)
                    pieces.append((z_stop, z_s, r_s))
                if r_ap is None:
                    continue
                if not (z_s[0] < z_ap <= z_s[-1]):
                    radii.append(None)              # the beam does not reach this aperture
                    continue
                r_before = np.interp(z_ap, z_s, r_s)
                slope = np.interp(z_ap, z_s, np.gradient(r_s, z_s)) if z_s.size > 1 else np.nan  # dr/dz, rad
                s_before = scale                    # launch scale (start angle / ang00) arriving here
                trimmed = False
                for _ in range(5):          # repeat in case the field is not quite linear in the scale
                    r_at = np.interp(z_ap, z_s, r_s)
                    if r_at <= r_ap:
                        break
                    scale *= 0.999 * r_ap / r_at
                    z_s, r_s, stop = trace(scale)
                    trimmed = True
                if trimmed:
                    pieces.append((z_ap, z_s, r_s))
                radii.append((r_before, np.interp(z_ap, z_s, r_s) if trimmed else r_before,
                              slope, s_before, scale))
            transmission.append(scale ** 2)
            ap_stats.append((radii, lens_cuts))

            # transmitted beam: each piece from its own aperture up to the next trimming aperture
            bounds = [p[0] for p in pieces[1:]] + [np.inf]
            z_env, r_env = [], []
            for (z_from, z, r), z_to in zip(pieces, bounds):
                keep = (z >= z_from) & (z < z_to)
                z_env.append(z[keep])
                r_env.append(r[keep])
                # part of this beam removed by the next aperture: faint dashed red beyond it
                if np.isfinite(z_to):
                    r_cut = np.where(z >= z_to, r, np.nan)
                    for sign in (1, -1):
                        self.canvas.ax1.plot(z, sign * r_cut, color='red', lw=0.8, ls='--', alpha=0.5, zorder=3)
            z_env, r_env = np.concatenate(z_env), np.concatenate(r_env)

            in_map = (z_env >= Z.min()) & (z_env <= Z.max())
            left_map |= bool(np.any(r_env[in_map] > R.max()))

            if N == 1:
                self.canvas.ax1.fill_between(z_env, r_env, -r_env, color='blue', alpha=0.25, zorder=3)
            else:
                self.canvas.ax1.plot(z_env, r_env, color='blue', lw=1, zorder=3)
                self.canvas.ax1.plot(z_env, -r_env, color='blue', lw=1, zorder=3)

        print(f"Transmission = {np.mean(transmission):.3e}")
        transmitted = np.mean(transmission)          # fraction of the beam reaching the end
        title = f"Beam transmitted \u2248 {transmitted:.3g} ({100 * transmitted:.3g} %)"
        if left_map:
            title += f"  |  WARNING: beam left the field map (r > {R.max():g} mm), field taken as 0 there"
        if stops['iron']:
            title += f"  |  Outer rays hit the lens iron at z ≈ {min(stops['iron']):.0f} mm and were removed"
        if stops['mirror']:
            title += (f"  |  Outer rays turned back by the field at z ≈ {min(stops['mirror']):.0f} mm "
                      f"(magnetic mirror) and were removed")
        self.canvas.ax1.set_title(title, fontsize=8, pad=22)   # pad clears the aperture labels above the axes
        self.canvas.ax1.set_xlabel('Z-Axis(mm)', fontsize=10, color='blue')
        self.canvas.ax1.set_ylabel('Radius(mm)', fontsize=10, color='blue')
        self.canvas.ax1.set_xlim(self.xlim((min(Z0), max(Z0))))
        self.canvas.ax1.set_ylim([-rlim, rlim])

        max_B0 = np.max(np.abs(BZ0)) * 1.1
        self.canvas.ax2.plot(Z0, np.abs(BZ0), color='crimson', linestyle='--', lw=1)
        self.canvas.ax2.set_ylim([-max_B0, max_B0])

        self.canvas.draw()

        self.def_update_table(z_array=Z0 * 1e-3, B_array=BZ0, Vacc=V_acc)
        transmissivity, gauss = self.fill_aperture_table(ap_stats)
        self.set_result(15, "n/a" if transmissivity is None else f"{transmissivity:.3e}")
        self.set_result(16, "n/a" if gauss is None else f"{gauss:.3e}")


class MainWindow(QMainWindow):

    def __init__(self):
        super().__init__()
        self.setWindowTitle("SEM Simulator V2")
        self.resize(1600, 950)

        # Create the central tab widget
        self.tabs = QTabWidget()
        self.setCentralWidget(self.tabs)

        # Initialize tabs
        self.tab1 = self.setup_tab1()
        self.tab2 = self.setup_tab2()
        self.tab3 = self.setup_tab3()

        # Add tabs to the tab widget
        self.tabs.addTab(self.tab2, "BARC SEM")
        self.tabs.addTab(self.tab3, "HITACHI SEM")
        self.tabs.addTab(self.tab1, "Three Lens SEM")

    def setup_tab1(self):
        # ThreeLens_Brz_data(z12, z23, ncoil, ic1, ic2, ic3, Liner_Dia)
        lens_fields = [
            ("z12", "Gap btw Lens1 & Lens2 (mm):", "100.0", True),
            ("z23", "Gap between Lens2 and Obj (mm):", "200.0", True),
            ("Liner_dia", "Liner Diameter (mm):", "6.0", True),
            ("PPGap", "Pole Piece Gap (mm):", "6.0", False),
            ("Ncoil", "Condensor 1 Coil Turns:", "2500", True),
            ("ic1", "Condensor 1 Current (Amp):", "0.1", True),
            ("Ncoil2", "Condensor 2 Coil Turns:", "2500", False),
            ("ic2", "Condensor 2 Current (Amp):", "0.1", True),
            ("Ncoil3", "Objective Coil Turns:", "2500", False),
            ("ic3", "Objective Current (Amp):", "0.1", True),
        ]
        return SEMTab(lens_fields, ThreeLens_Brz_data,
                      gen_args=["z12", "z23", "Ncoil", "ic1", "ic2", "ic3", "Liner_dia"],
                      data_file=os.path.join(REPO, 'ThreeLens_BField_data.npy'), z_top=200, z_img="400.0",
                      geometry=ThreeLens_geometry, geom_args=["z12", "z23", "Liner_dia"])

    def setup_tab2(self):
        # BARC_Brz_data(ncoil01, ic1, ncoil02, ic2, pp_gap, material, pp_dia, clgap,
        #               cond_dr, cond_dz, obj_dr, obj_dz)
        lens_fields = [
            ("Ncoil", "Cond. Turns:", "3600", True),
            ("ic1", "I_Cond (Amp):", "0.1", True),
            ("Ncoil2", "Obj. Turns:", "2000", True),
            ("ic2", "I_Obj (Amp):", "0.1", True),
            ("PPGap", "PP_Gap (mm):", "1.0", True),
            ("PPDia", "PP_Dia (mm):", "1.5", True),
            ("CLGap", "CLGap (mm):", "0.0", True),
            ("Material", "Yoke Material:", "Linear", MATERIALS),
            # The Cond./Obj. dr, dz shift inputs belonged to BARCSEM_PyFEMM_18Nov26_ObjOpt.py, which is not in
            # the code dump; BARC_geometry of BARCSEM_PyFEMM_13Oct26.py takes no shifts
        ]
        shifts = []
        return SEMTab(lens_fields, BARC_Brz_data,
                      gen_args=["Ncoil", "ic1", "Ncoil2", "ic2", "PPGap", "Material", "PPDia", "CLGap", *shifts],
                      data_file=os.path.join(REPO, 'BARCSEM_BField_data.npy'), z_top=325, z_img="400.0",
                      geometry=BARC_geometry, geom_args=["PPGap", "PPDia", "CLGap", *shifts],
                      library=geo is not None and BARC_Thermal_PyFEMM is not None)

    def setup_tab3(self):
        # Hitachi_Brz_data(ncoil_cond, ic_cond, ncoil_obj, ic_obj, material, pp_gap, clgap)
        lens_fields = [
            ("Ncoil", "Cond. Turns:", "3600", True),
            ("ic1", "I_Cond (Amp):", "0.2", True),
            ("Ncoil2", "Obj. Turns:", "2000", True),
            ("ic2", "I_Obj(Amp):", "0.1", True),
            ("PPGap", "PP_Gap (mm):", "4.0", True),
            ("CLGap", "CLGap (mm):", "0.0", True),
            ("Material", "Yoke Material:", "Linear", MATERIALS),
        ]
        return SEMTab(lens_fields, Hitachi_Brz_data,
                      gen_args=["Ncoil", "ic1", "Ncoil2", "ic2", "Material", "PPGap", "CLGap"],
                      data_file=os.path.join(REPO, 'HitachiSEM_BField_data.npy'), z_top=330, z_img="400.0",
                      geometry=Hitachi_geometry, geom_args=["PPGap", "CLGap"],
                      # PyFEMM Heat Analysis (BARC_Thermal_PyFEMM.run) of the Hitachi file geometry; Condensor
                      # Yoke1 is the inner pole. Coil wire 0.9 mm as in Hitachi_Brz_data.
                      thermal=dict(parts={'condensor_pts': 'Condensor Yoke', 'pole_pts': 'Condensor Yoke1',
                                          'cond_coil': 'Condensor Coil', 'Obj_pts': 'Objective Yoke',
                                          'Obj_coil': 'Objective Coil'},
                                   wire_d=0.9, out_dir=os.path.join(REPO, 'Hitachi_Thermal_GUI'),
                                   name="Hitachi file") if BARC_Thermal_PyFEMM else None)


if __name__ == "__main__":
    app = QApplication(sys.argv)
    # Create a global font and apply it to the entire app
    global_font = QFont("Helvetica", 13)
    QApplication.setFont(global_font)
    app.setStyleSheet("QLabel { font-size: 10pt; } QSpinBox, QDoubleSpinBox, QComboBox { font-size: 10pt; } "
                      "QGroupBox { font-size: 10pt; }")
    window = MainWindow()
    window.show()
    sys.exit(app.exec_())
