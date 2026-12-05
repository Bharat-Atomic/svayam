"""
BARC SEM with an immersion objective: the BARC condensor (BARC_geometry) is kept and the objective is
replaced by a lens whose pole-piece gap holds the specimen, so the specimen sits in the peak field.
(The side-entry slot for the specimen holder is not modelled - FEMM axisymmetric only.)
"""
import os

import femm
import numpy as np

from BARCSEM_PyFEMM_13Oct26 import BARC_geometry, draw_polygon
from femm_materials import add_iron

OBJ_GAP_Z = 15.0      # FEMM z (mm) of the objective gap centre = specimen position (plot z = 325 - 15 = 310)


def BARC_Imm_geometry(pp_gap, obj_gap=5.0, obj_bore=2.0):
    """ Returns the lens cross-section as a list of (name, 'yoke'|'coil', [[r, z], ...]) in FEMM mm
        pp_gap : condensor pole piece gap,  obj_gap : objective pole-piece gap,  obj_bore : objective bore radius """
    pp_gap, obj_gap, obj_bore = float(pp_gap), float(obj_gap), float(obj_bore)
    z_up = OBJ_GAP_Z + obj_gap / 2      # upper pole face
    z_lo = OBJ_GAP_Z - obj_gap / 2      # lower pole face

    condensor = [part for part in BARC_geometry(pp_gap) if part[0].startswith('Condensor')]

    Obj_pts = [
        [obj_bore, z_up],               # upper pole tip
        [obj_bore, z_up + 7.5],
        [6.0, z_up + 22.5],             # bore opens above the tip
        [6.0, 139.0],
        [62.0, 139.0],                  # top plate
        [62.0, -30.0],                  # outer wall
        [obj_bore, -30.0],              # bottom plate
        [obj_bore, z_lo],               # lower pole bore
        [6.0, z_lo],                    # lower pole tip face
        [24.0, -20.0],                  # lower pole cone
        [52.0, -20.0],
        [52.0, 130.0],
        [20.0, 130.0],
        [20.0, z_up + 32.5],
        [6.0, z_up]                     # upper pole cone back to the tip face
        ]

    Obj_coil = [
        [26, 125],
        [50, 125],
        [50, -15],
        [26, -15]
        ]

    return condensor + [
        ('Objective Yoke', 'yoke', Obj_pts),
        ('Objective Coil', 'coil', Obj_coil)
    ]


def BARC_Imm_Brz_data(ncoil01, ic1, ncoil02, ic2, pp_gap, material='Linear', obj_gap=5.0, obj_bore=2.0):
    """ Condensor : ncoil01 turns, ic1 Amp,  Immersion objective : ncoil02 turns, ic2 Amp
        pp_gap : condensor pole piece gap (mm);  obj_gap, obj_bore : objective gap and bore radius (mm)
        material : yoke material, one of femm_materials.MATERIALS ('Linear' = mu_r 4000)
        Saves [r, z, Br, Bz] to D:/FESEM_V1/BARCImm_BField_data.npy """

    try:
        ncoil01 = float(ncoil01)
        ic1 = float(ic1)
        ncoil02 = float(ncoil02)
        ic2 = float(ic2)
        pp_gap = float(pp_gap)

        femm.openfemm(1)
        femm.newdocument(0)
        femm.mi_probdef(0,'millimeters','axi',1e-8)

        ####### Setting up the geometry (All dimensions are in mm) #############
        femm.mi_addnode(0,0)

        for name, kind, pts in BARC_Imm_geometry(pp_gap, obj_gap, obj_bore):
            draw_polygon(pts)

        #Make Open Area Boundary Condition
        femm.mi_makeABC()

        # Add block labels, one to each the steel, coil, and air regions.
        femm.mi_addblocklabel(15,275);   # Air
        femm.mi_addblocklabel(15,250);   # Condensor Yoke
        femm.mi_addblocklabel(12,199);    # Inner Yoke
        femm.mi_addblocklabel(30,200);    # Cond Coil
        femm.mi_addblocklabel(57,50);    # Obj Yoke (outer wall)
        femm.mi_addblocklabel(38,55);    # Obj Coil

        #Add Material
        femm.mi_addmaterial('Air', 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0);
        femm.mi_addmaterial('Coil', 1, 1, 0, 0, 58, 0, 0, 1, 3, 0, 0, 1, 0.9);
        iron = add_iron(material, 4000)

        # Apply the materials to the appropriate block labels
        femm.mi_selectlabel(15,275);
        femm.mi_setblockprop('Air', 0, 1, '<None>', 0, 0, 0);
        femm.mi_clearselected()

        for r, z in ((15,250), (12,199), (57,50)):
            femm.mi_selectlabel(r,z);
            femm.mi_setblockprop(iron, 0, 1, '<None>', 0, 0, 0);
            femm.mi_clearselected()

        femm.mi_addcircprop('icoil1', ic1, 1);
        femm.mi_selectlabel(30,200);
        femm.mi_setblockprop('Coil', 0, 2, 'icoil1', 0, 0, ncoil01);
        femm.mi_clearselected()

        femm.mi_addcircprop('icoil2', ic2, 1);
        femm.mi_selectlabel(38,55);
        femm.mi_setblockprop('Coil', 0, 2, 'icoil2', 0, 0, ncoil02);
        femm.mi_clearselected()

        femm.mi_saveas('BARCImm_BField.fem')

        # Now,analyze the problem and load the solution when the analysis is finished
        femm.mi_showmesh()
        femm.mi_analyze()
        femm.mi_loadsolution()

        # same sampling grid as BARC_Brz_data
        zee = np.linspace(-100.0, 400.0, 2501)
        ree = np.linspace(0, 4, 101)
        data = np.array([[r, z, *femm.mo_getb(r, z)] for z in zee for r in ree])

        os.chdir(os.path.dirname(os.path.abspath(__file__)))
        ofn = 'BARCImm_BField_data.npy'
        np.save(ofn,data)
        print(ofn + ' is saved !!')

        femm.closefemm()
        return data

    except ValueError:
        print("Error: Input was not a valid number")


if __name__ == "__main__":
    BARC_Imm_Brz_data(3560, 1.3, 1680, 1.0, 3, 'ASTM A848')
