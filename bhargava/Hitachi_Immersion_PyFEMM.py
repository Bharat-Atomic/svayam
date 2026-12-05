"""
Hitachi S2300 with an immersion objective: the Hitachi condensor (Hitachi_geometry) is kept and the
objective is replaced by a lens whose pole-piece gap holds the specimen, so the specimen sits in the peak field.
(The side-entry slot for the specimen holder is not modelled - FEMM axisymmetric only.)
"""
import os

import femm
import numpy as np

from femm_materials import add_iron
from Hitachi_S2300_PyFEMM_15Oct2026 import Hitachi_geometry, draw_polygon

OBJ_GAP_Z = -30.0     # FEMM z (mm) of the objective gap centre = specimen position (plot z = 330 + 30 = 360)


def Hitachi_Imm_geometry(obj_gap=6.0, obj_bore=2.5):
    """ Returns the lens cross-section as a list of (name, 'yoke'|'coil', [[r, z], ...]) in FEMM mm
        obj_gap : objective pole-piece gap,  obj_bore : objective bore radius """
    obj_gap, obj_bore = float(obj_gap), float(obj_bore)
    z_up = OBJ_GAP_Z + obj_gap / 2      # upper pole face
    z_lo = OBJ_GAP_Z - obj_gap / 2      # lower pole face

    condensor = [part for part in Hitachi_geometry() if part[0].startswith('Condensor')]

    Obj_Yoke = [
        [obj_bore, z_up],               # upper pole tip
        [obj_bore, z_up + 7.0],
        [5.0, z_up + 22.0],             # bore opens above the tip
        [5.0, 87.5],
        [56.0, 87.5],                   # top plate
        [56.0, -65.0],                  # outer wall
        [obj_bore, -65.0],              # bottom plate
        [obj_bore, z_lo],               # lower pole bore
        [7.5, z_lo],                    # lower pole tip face
        [22.0, -57.0],                  # lower pole cone
        [50.0, -57.0],
        [50.0, 79.5],
        [18.5, 79.5],
        [18.5, 0.0],
        [7.5, z_up]                     # upper pole cone back to the tip face
    ]

    Obj_Coil = [
        [26.0, 75.0],
        [26.0, -50.0],
        [48.0, -50.0],
        [48.0, 75.0]
    ]

    return condensor + [
        ('Objective Yoke', 'yoke', Obj_Yoke),
        ('Objective Coil', 'coil', Obj_Coil)
    ]


def Hitachi_Imm_Brz_data(ncoil02, ic2, ncoil01, ic1, material='Linear', obj_gap=6.0, obj_bore=2.5):
    """ Condensor : ncoil02 turns, ic2 Amp,  Immersion objective : ncoil01 turns, ic1 Amp
        obj_gap, obj_bore : objective gap and bore radius (mm)
        material : yoke material, one of femm_materials.MATERIALS ('Linear' = mu_r 2100)
        Saves [r, z, Br, Bz] to D:/FESEM_V1/HitachiImm_BField_data.npy """

    try:
        ncoil01 = float(ncoil01)
        ic1 = float(ic1)
        ncoil02 = float(ncoil02)
        ic2 = float(ic2)

        femm.openfemm(1)
        femm.newdocument(0)
        femm.mi_probdef(0,'millimeters','axi',1e-8)

        ####### Setting up the geometry (All dimensions are in mm) #############
        femm.mi_addnode(0,0)

        for name, kind, pts in Hitachi_Imm_geometry(obj_gap, obj_bore):
            draw_polygon(pts)

        #Make Open Area Boundary Condition
        femm.mi_makeABC()

        femm.mi_addblocklabel(20,275);   # Air
        femm.mi_addblocklabel(53,10);   # Obj Yoke (outer wall)
        femm.mi_addblocklabel(37,10);    # Obj Coil
        femm.mi_addblocklabel(26,256);   # Cond Yoke
        femm.mi_addblocklabel(7,190);   # Cond Yoke1
        femm.mi_addblocklabel(26,190);   # Cond Coil

        #Add Material
        femm.mi_addmaterial('Air', 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0);
        femm.mi_addmaterial('Coil', 1, 1, 0, 0, 58, 0, 0, 1, 3, 0, 0, 1, 0.9);
        iron = add_iron(material, 2100)

        # Apply the materials to the appropriate block labels
        femm.mi_selectlabel(20,275);
        femm.mi_setblockprop('Air', 0, 1, '<None>', 0, 0, 0);
        femm.mi_clearselected()

        for r, z in ((53,10), (26,256), (7,190)):     # Obj_Yoke, Cond_Yoke, Cond_Yoke1
            femm.mi_selectlabel(r,z);
            femm.mi_setblockprop(iron, 0, 1, '<None>', 0, 0, 0);
            femm.mi_clearselected()

        femm.mi_addcircprop('icoil1', ic1, 1);
        femm.mi_selectlabel(37,10); #Obj_Coil
        femm.mi_setblockprop('Coil', 0, 2, 'icoil1', 0, 0, ncoil01);
        femm.mi_clearselected()

        femm.mi_addcircprop('icoil2', ic2, 1);
        femm.mi_selectlabel(26,190); #Cond_Coil
        femm.mi_setblockprop('Coil', 0, 2, 'icoil2', 0, 0, ncoil02);
        femm.mi_clearselected()

        femm.mi_saveas('HitachiImm_BField.fem')

        # Now,analyze the problem and load the solution when the analysis is finished
        femm.mi_showmesh()
        femm.mi_analyze()
        femm.mi_loadsolution()

        # same sampling grid as Hitachi_Brz_data
        zee = np.linspace(-100.0, 400.0, 2501)
        ree = np.linspace(0, 4, 101)
        data = np.array([[r, z, *femm.mo_getb(r, z)] for z in zee for r in ree])

        os.chdir(os.path.dirname(os.path.abspath(__file__)))
        ofn = 'HitachiImm_BField_data.npy'
        np.save(ofn,data)
        print(ofn + ' is saved !!')

        femm.closefemm()
        return data

    except ValueError:
        print("Error: Input was not a valid number")


if __name__ == "__main__":
    Hitachi_Imm_Brz_data(4000, 1.3, 1600, 1.0, 'ASTM A848')
