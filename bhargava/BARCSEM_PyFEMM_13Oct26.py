import os

import femm
import numpy as np

from femm_materials import add_iron


def draw_polygon(pts):
    n = len(pts)
    for i in range(n):
        x1, y1 = pts[i]
        x2, y2 = pts[(i + 1) % n]
        femm.mi_drawline(x1, y1, x2, y2)


CLGAP_MAX = 5.0       # mm, largest CLGap accepted


def BARC_geometry(pp_gap, pp_dia=1.5, clgap=0.0):
    """ Returns the lens cross-section as a list of (name, 'yoke'|'coil', [[r, z], ...]) in FEMM mm
        pp_gap : condensor pole piece gap (mm)
        pp_dia : condensor pole-tip bore diameter (mm); the tips sit at r = pp_dia / 2
        clgap  : how far (mm) the inner pole's faces and the facing yoke faces move outwards together
                 (0 to CLGAP_MAX) """
    pp_gap = float(pp_gap)
    pp_r = 0.5 * float(pp_dia)
    clgap = float(clgap)
    # the inner pole's top tip runs out to r = 2 at z = 223, so a wider bore would make its outline cross itself
    if not 0 < pp_r < 2:
        raise ValueError(f"PP_Dia must be between 0 and 4 mm (got {float(pp_dia):g})")
    # clgap moves the pole faces and the facing yoke faces together, so the gaps stay pp_gap.
    # The lower yoke tip (z = 155 - pp_gap - clgap at r = 6) reaches the bottom plate (z = 144) when
    # pp_gap + clgap = 11 (the upper tip reaches the top plate only at 17)
    if not 0 <= clgap <= CLGAP_MAX:
        raise ValueError(f"CLGap must be between 0 and {CLGAP_MAX:g} mm (got {clgap:g})")
    if pp_gap + clgap >= 11:
        raise ValueError(f"Pole piece gap + CLGap must be less than 11 mm, or the lower yoke tip "
                         f"runs into the bottom plate (got {pp_gap + clgap:g})")

    #------------------------------------------------------------------------------
    #Filler Module

    """filler_pts = [
        [2.5, 323.5],   # A01
        [14.5, 323.5],  # A02
        [14.5, 316.5],  # A03
        [32.5, 316.5],  # A04
        [32.5, 255.5],  # A05
        [6, 255.5],    # A06
        [6, 320],       # A11
        [3.5, 320],     # A12
        [2.5, 322]     # A13
    ]"""

    pp_upper = 225
    pp_lower = 169

    condensor_pts = [
        [pp_r, pp_upper+pp_gap+clgap],
        [pp_r, pp_upper+pp_gap+2+clgap],
        [4.5, 231.5+pp_gap+clgap],
        [6.0, 238+pp_gap+clgap],
        [6.0, 255],
        [55, 255],
        [55, 144],
        [6, 144],
        [6, 155-pp_gap-clgap],
        [4.5, 162-pp_gap-clgap],
        [pp_r, pp_lower-pp_gap-2-clgap],
        [pp_r, pp_lower-pp_gap-clgap],
        [17.0, pp_lower-pp_gap-clgap],
        [17.0, 154-clgap],
        [42.5, 154-clgap],
        [42.5, 244-clgap],
        [17.0, 244-clgap],
        [17.0, pp_upper+pp_gap+clgap]
    ]

    pole_pts = [
        [pp_r, 225.0+clgap],
        [17.0, 225.0+clgap],
        #[9.5, 212.0],
        #[14.0, 212.0],
        #[14.0, 181.0],
        #[9.5, 181.0],
        [17.0, 169.0-clgap],
        [pp_r, 169-clgap],
        [pp_r, 171-clgap],
        [2, 171-clgap],
        [4.1, 173-clgap],
        [4.1, 221+clgap],
        [4, 221+clgap],
        [2, 223+clgap],
        [pp_r, 223+clgap]
        ]

    cond_coil = [
        [20,242-clgap],
        [40,242-clgap],
        [40,158-clgap],
        [20,158-clgap]
        ]

    Obj_pts = [
        [20, 139],
        [62, 139],
        [62, 58],
        [25, 14],
        [22, 12],
        [3.5, 12],  # Initial value 3.5
        [3.5, 17],  # Initial value 3.5
        [21.5, 17],
        [52, 57],
        [52, 130],
        [30, 130],
        [30, 51],
        [18, 22],
#        [8.0, 22],
#        [8.0, 30],
        [15, 22], # Upper Pole -> Change the first coordinate
        [15, 30], # Upper Pole -> Change the first coordinate
        [20, 51]
        ]

    Obj_coil = [
        [32, 128],
        [50, 128],
        [50, 63],
        [32, 63]
        ]

    return [
        ('Condensor Yoke', 'yoke', condensor_pts),
        ('Condensor Pole', 'yoke', pole_pts),
        ('Condensor Coil', 'coil', cond_coil),
        ('Objective Yoke', 'yoke', Obj_pts),
        ('Objective Coil', 'coil', Obj_coil)
    ]


def BARC_Brz_data(ncoil01, ic1, ncoil02, ic2, pp_gap, material='Linear', pp_dia=1.5, clgap=0.0):
    """ Condensor : ncoil01 turns, ic1 Amp,  Objective : ncoil02 turns, ic2 Amp
        pp_gap : condensor pole piece gap (mm).
        pp_dia : condensor pole-tip bore diameter (mm); the tips sit at r = pp_dia / 2.
        clgap  : rise (mm) of the inner pole's top face and the upper yoke tip (see BARC_geometry).
        material : yoke material, one of femm_materials.MATERIALS ('Linear' = mu_r 4000)
        Saves [r, z, Br, Bz] to D:/FESEM_V1/BARCSEM_BField_data.npy """

    BARC_geometry(pp_gap, pp_dia, clgap)   # raises on an out-of-range input before FEMM starts (shown by the GUI)

    try:
        ncoil01 = float(ncoil01)
        ic1 = float(ic1)
        ncoil02 = float(ncoil02)
        ic2 = float(ic2)
        pp_gap = float(pp_gap)
        pp_dia = float(pp_dia)

        femm.openfemm(1)
        femm.newdocument(0)
        femm.mi_probdef(0,'millimeters','axi',1e-8)
        #femm.mi_smartmesh(1)

        ####### Setting up the geometry (All dimensions are in mm) #############
        femm.mi_addnode(0,0)

        for name, kind, pts in BARC_geometry(pp_gap, pp_dia, clgap):
            draw_polygon(pts)

        #Make Open Area Boundary Condition
        femm.mi_makeABC()

        # Add block labels, one to each the steel, coil, and air regions.
        #femm.mi_addblocklabel(15,275);   # Filler
        femm.mi_addblocklabel(15,275);   # Air
        femm.mi_addblocklabel(15,250);   # Condensor Yoke
        femm.mi_addblocklabel(12,199);    # Inner Yoke
        femm.mi_addblocklabel(30,200);    # Cond Coil
        femm.mi_addblocklabel(40,135);   # Obj Yoke
        femm.mi_addblocklabel(40,100);    # Obj Coil

        #Add Material
        femm.mi_addmaterial('Air', 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0);
        femm.mi_addmaterial('Coil', 1, 1, 0, 0, 58, 0, 0, 1, 3, 0, 0, 1, 0.9);#5588);
        femm.mi_addmaterial('LinearIron', 2100, 2100, 0, 0, 0, 0, 0, 1, 0, 0, 0);
        iron = add_iron(material, 4000)

        # Apply the materials to the appropriate block labels
        femm.mi_selectlabel(15,275);
        femm.mi_setblockprop('Air', 0, 1, '<None>', 0, 0, 0);
        femm.mi_clearselected()

        femm.mi_selectlabel(15,250);
        femm.mi_setblockprop(iron, 0, 1, '<None>', 0, 0, 0);
        femm.mi_clearselected()

        femm.mi_selectlabel(12,199);
        femm.mi_setblockprop(iron, 0, 1, '<None>', 0, 0, 0);
        femm.mi_clearselected()

        femm.mi_selectlabel(40,135);
        femm.mi_setblockprop(iron, 0, 1, '<None>', 0, 0, 0);
        femm.mi_clearselected()

        femm.mi_addcircprop('icoil1', ic1, 1);
        femm.mi_selectlabel(30,200);
        femm.mi_setblockprop('Coil', 0, 2, 'icoil1', 0, 0, ncoil01);
        femm.mi_clearselected()

        femm.mi_addcircprop('icoil2', ic2, 1);
        femm.mi_selectlabel(40,100);
        femm.mi_setblockprop('Coil', 0, 2, 'icoil2', 0, 0, ncoil02);
        femm.mi_clearselected()

        #------------------------------------------------------------------------------

        femm.mi_saveas('BARC_BField.fem')

        # Now,analyze the problem and load the solution when the analysis is finished
        femm.mi_showmesh()
        femm.mi_analyze()
        femm.mi_loadsolution()

        zee1 = -50.00
        zee2 = 300.00
        nzee = int((zee2-zee1)*4 + 1)
        print(zee1, zee2, nzee)
        zee = np.linspace(zee1, zee2, nzee)
        ree1 = 0
        ree2 = 4
        nree = int((ree2-ree1)*20 + 1)
        print(ree1, ree2, nree)
        ree = np.linspace(ree1, ree2, nree)
        data = np.array([])

        for i in range(len(zee)):
            for j in range(len(ree)):
                B = femm.mo_getb(ree[j], zee[i])
                d = np.array([ree[j], zee[i], B[0], B[1]])
                data = np.append(data,d)

        data = np.reshape(data,(-1,4))

        os.chdir(os.path.dirname(os.path.abspath(__file__)))
        ofn = 'BARCSEM_BField_data.npy'
        np.save(ofn,data)
        print(ofn + ' is saved !!')

        femm.closefemm()
        return data

    except ValueError:
        print("Error: Input was not a valid number")


if __name__ == "__main__":
    import matplotlib.pyplot as plt
    from matplotlib.colors import TwoSlopeNorm

    data = BARC_Brz_data(3600, 0.1, 1800, 0.1, 1)

    # data: (N, 4) array -> columns [r, z, Br, Bz]
    r, z, Br, Bz = data[:, 0], data[:, 1], data[:, 2], data[:, 3]

    fig, axes = plt.subplots(1, 2, figsize=(12, 6), sharey=True)

    for ax, B, name in zip(axes, [Br, Bz], ["B$_r$", "B$_z$"]):
        lim = np.abs(B).max()
        norm = TwoSlopeNorm(vmin=-lim, vcenter=0, vmax=lim)   # zero = white
        cf = ax.tricontourf(r, z, B, levels=100, cmap="RdBu_r", norm=norm)
        fig.colorbar(cf, ax=ax, label=f"{name} (T)")
        ax.set_title(f"{name} intensity map")
        ax.set_xlabel("r (mm)")
        ax.set_aspect("auto")

    axes[0].set_ylabel("z (mm)")
    plt.show()
