# -*- coding: utf-8 -*-
"""
Created on Thu Oct 15 12:51:03 2026

@author: boron
"""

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


PP_GAP_MAX = 5.5      # mm; a wider gap would push the pole tip past the yoke's 45-degree shoulder
CLGAP_MAX = 5.0       # mm, largest CLGap accepted (as BARC)


def Hitachi_geometry(pp_gap=3.0, clgap=0.0):
    """ Returns the lens cross-section as a list of (name, 'yoke'|'coil', [[r, z], ...]) in FEMM mm
        pp_gap : condensor pole piece gap (mm), between each end of Condensor Yoke1 and the outer yoke
        clgap  : how far (mm) the inner pole's (Condensor Yoke1) faces and the facing yoke tips move
                 outwards together, as in BARC_geometry (0 to CLGAP_MAX) """
    PP_Gap = float(pp_gap)
    clgap = float(clgap)
    if not 0 < PP_Gap < PP_GAP_MAX:
        raise ValueError(f"Condensor pole piece gap must be between 0 and {PP_GAP_MAX} mm (got {PP_Gap:g})")
    # clgap moves the pole faces and the facing yoke tips together, so the gaps stay PP_Gap.
    # The tips' shoulders (z = 136.5 - PP_Gap - clgap and 231.5 + PP_Gap + clgap at r = 12) reach the
    # yoke's inner plates (z = 115.5 and 252.5) only at PP_Gap + clgap = 21, beyond both limits.
    if not 0 <= clgap <= CLGAP_MAX:
        raise ValueError(f"CLGap must be between 0 and {CLGAP_MAX:g} mm (got {clgap:g})")
    Obj_Yoke = [
        [56.0, 87.5],
        [44.0, 87.5],
        [44.0, 79.5],
        [40.0, 79.5],
        [40.0, 72.0],
        [18.5, 72.0],
        #[18.5, 5.5],
        [18.5, -7.5],
        #[5.0, -9.5],
        #[8.0, -7.5], # Upper Lip
        #[8.0, -11.5],     # Upper Lip
        #[15.5, -11.5],    # Upper Lip
        [25.0, -7.5],
        [25.0, 11.5],
        [26.0, 11.5],
        [26.0, 61.5],
        [49.0, 61.5],
        [49.0, 11.5],
        [50.0, 11.5],
        [50.0, 5.5],
        [47.5, 5.5],
        [47.5, 2.5],
        [23.0, -24.0],
        #[23.0, -28.0],# Lower Lip
        [18.0, -24.0],     # Lower Lip
        [18.0, -29.0],
        [24.5, -29.0],
        [52.5, 0.0],
        [56.0, 0.0]
    ]
    
    Obj_Coil = [
        [27.0, 60.0],
        [27.0, 10.0],
        [48.0, 10.0],
        [48.0, 60.0]
    ]
    
    Obj_Yoke = (np.array(Obj_Yoke) - [5, 0]).tolist()   # shift radially inward by 5 mm
    Obj_Coil = (np.array(Obj_Coil) - [5, 0]).tolist()
    
    Cond_Yoke = [
        [4.0, 107.0],
        [40.0, 107.0],
        [45.0, 107.0],
        [45.0, 260.5],
        [4.0, 260.5],
        [4.0, 229.0 + PP_Gap + clgap],
        [9.5, 229.0 + PP_Gap + clgap],
        [12.0, 231.5 + PP_Gap + clgap],
        [12.0, 252.5],
        [39.5, 252.5],
        [39.5, 115.5],
        [12.0, 115.5],
        [12.0, 136.5 - PP_Gap - clgap],
        [9.5, 139.0 - PP_Gap - clgap],
        [4.0, 139.0 - PP_Gap - clgap]
    ]

    Cond_Yoke1 = [
        [4.0, 139.0 - clgap],
        [9.5, 139.0 - clgap],
        [12.0, 141.5 - clgap],
        [12.0, 226.5 + clgap],
        [9.5, 229.0 + clgap],
        [4.0, 229.0 + clgap],
        ]

    Cond_Coil = [
        [16.0, 251.0],
        [38.0, 251.0],
        [38.0, 119.0],
        [16.0, 119.0]
        ]

    return [
        ('Objective Yoke', 'yoke', Obj_Yoke),
        ('Objective Coil', 'coil', Obj_Coil),
        ('Condensor Yoke', 'yoke', Cond_Yoke),
        ('Condensor Yoke1', 'yoke', Cond_Yoke1),
        ('Condensor Coil', 'coil', Cond_Coil)
    ]


def Hitachi_Brz_data(ncoil02, ic2, ncoil01, ic1, material='Linear', pp_gap=4.0, clgap=0.0):
    """ Condensor : ncoil02 turns, ic2 Amp,  Objective : ncoil01 turns, ic1 Amp
        material : yoke material, one of femm_materials.MATERIALS ('Linear' = mu_r 2100)
        pp_gap : condensor pole piece gap (mm)
        clgap  : outward move (mm) of Condensor Yoke1's faces and the facing yoke tips (see Hitachi_geometry)
        Saves [r, z, Br, Bz] to D:/FESEM_V1/HitachiSEM_BField.npy """

    Hitachi_geometry(pp_gap, clgap)    # raises on an out-of-range input before FEMM starts (shown by the GUI)

    try:
        ncoil01 = float(ncoil01)
        ic1 = float(ic1)
        ncoil02 = float(ncoil02)
        ic2 = float(ic2)

        femm.openfemm(1)
        femm.newdocument(0)
        femm.mi_probdef(0,'millimeters','axi',1e-8)
        #femm.mi_smartmesh(1)

        ####### Setting up the geometry (All dimensions are in mm) #############
        femm.mi_addnode(0,0)

        for name, kind, pts in Hitachi_geometry(pp_gap, clgap):
            draw_polygon(pts)

        #Make Open Area Boundary Condition
        femm.mi_makeABC()

        femm.mi_addblocklabel(20,275);   # Air
        femm.mi_addblocklabel(36,67.5);   # Obj Yoke
        femm.mi_addblocklabel(37,37);    # Obj Coil
        femm.mi_addblocklabel(26,256);   # Cond Yoke
        femm.mi_addblocklabel(7,190);   # Cond Yoke1
        femm.mi_addblocklabel(26,190);   # Cond Coil

        #Add Material
        femm.mi_addmaterial('Air', 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0);
        femm.mi_addmaterial('Coil', 1, 1, 0, 0, 58, 0, 0, 1, 3, 0, 0, 1, 0.9);#5588);
        femm.mi_addmaterial('LinearIron', 2100, 2100, 0, 0, 0, 0, 0, 1, 0, 0, 0);
        iron = add_iron(material, 2100)

        # Apply the materials to the appropriate block labels
        femm.mi_selectlabel(20,275);
        femm.mi_setblockprop('Air', 0, 1, '<None>', 0, 0, 0);
        femm.mi_clearselected()

        femm.mi_selectlabel(36,67.5); #Obj_Yoke
        femm.mi_setblockprop(iron, 0, 1, '<None>', 0, 0, 0);
        femm.mi_clearselected()

        femm.mi_addcircprop('icoil1', ic1, 1);
        femm.mi_selectlabel(37,37); #Obj_Coil
        femm.mi_setblockprop('Coil', 0, 2, 'icoil1', 0, 0, ncoil01);
        femm.mi_clearselected()

        femm.mi_selectlabel(26,256); #Cond_Yoke
        femm.mi_setblockprop(iron, 0, 1, '<None>', 0, 0, 0);
        femm.mi_clearselected()

        femm.mi_selectlabel(7,190); #Cond_Yoke1
        femm.mi_setblockprop(iron, 0, 1, '<None>', 0, 0, 0);
        femm.mi_clearselected()

        femm.mi_addcircprop('icoil2', ic2, 1);
        femm.mi_selectlabel(26,190); #Cond_Coil
        femm.mi_setblockprop('Coil', 0, 2, 'icoil2', 0, 0, ncoil02);
        femm.mi_clearselected()

        femm.mi_saveas('Hitachi_BField.fem')

        # Now,analyze the problem and load the solution when the analysis is finished
        femm.mi_showmesh()
        femm.mi_analyze()
        femm.mi_loadsolution()

        zee1 = -50.0
        zee2 = 300.0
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
        ofn = 'HitachiSEM_BField_data.npy'
        np.save(ofn,data)
        print(ofn + ' is saved !!')

        femm.closefemm()
        return data

    except ValueError:
        print("Error: Input was not a valid number")


if __name__ == "__main__":
    Hitachi_Brz_data(3600, 0.2, 2000, 0.1)
