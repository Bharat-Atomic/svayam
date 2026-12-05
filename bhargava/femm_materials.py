"""
Yoke (pole-piece) materials for the PyFEMM lens models.

'Linear'    : constant relative permeability (each model passes its own mu_r)
'AISI 1018' : FEMM library "1018 Steel" B-H curve (as-supplied, not annealed)
'ASTM A848' : low-carbon magnetic iron; FEMM library "Ingot iron, annealed" is used as the
              stand-in curve - replace with the supplier's DC curve when available
'Permendur' : 2V-Permendur (49Co-49Fe-2V); FEMM library "Vanadium Permendur" (Metals Handbook
              DC magnetization curves, same source as the A848 stand-in)
'Hiperco 50': 49Co-49Fe-2V high-saturation alloy (Carpenter Hiperco 50); FEMM library "Hiperco-50"
              (last point 62 kA/m, FEMM extrapolates beyond it)

Import after 'import femm'.
"""
import femm

# B (T), H (A/m) from C:/femm42/bin/matlib.dat
BH_CURVES = {
    'AISI 1018': [
        (0, 0), (0.2503, 238.73), (0.925, 795.78), (1.25, 1591.55), (1.39, 2387.32),
        (1.525, 3978.88), (1.71, 7957.75), (1.87, 15915.5), (1.955, 23873.25),
        (2.02, 39788.75), (2.11, 79577.5), (2.225, 159155), (2.43, 318310)],
    'ASTM A848': [
        (0, 0), (0.07298, 49.516), (0.08385, 50.549), (0.14635, 57.219), (0.16265, 59.020),
        (0.16809, 59.632), (0.22062, 65.438), (0.33561, 77.168), (0.37455, 81.246),
        (0.39084, 82.936), (0.52123, 97.785), (0.78470, 133.137), (1.01289, 179.467),
        (1.35808, 326.553), (1.45206, 445.517), (1.47978, 515.113), (1.63601, 2179.83),
        (1.65811, 2710.77), (1.70837, 4063.03), (1.80395, 7492.93), (1.84630, 9413.10),
        (1.90508, 12848.3), (1.96447, 17537.3), (1.97384, 18470.3), (2.02750, 24695),
        (2.04971, 28261), (2.19135, 75773), (2.20130, 81487.7), (2.29524, 147327),
        (2.43828, 260917), (2.48192, 295570), (2.51411, 321180)],
    'Permendur': [
        (0, 0), (0.10411, 88.5789), (0.12360, 93.2813), (0.15214, 100.285), (0.17615, 105.604),
        (0.18113, 106.700), (0.19834, 110.057), (0.21857, 113.514), (0.22596, 114.690),
        (0.54643, 154.431), (0.85717, 187.443), (1.19880, 257.632), (1.48260, 381.083),
        (1.58100, 458.930), (1.75840, 701.234), (1.81530, 810.497), (1.81920, 818.926),
        (1.82740, 836.040), (2.03270, 1492.47), (2.13620, 2122.34), (2.25740, 3638.10),
        (2.29870, 4618.16), (2.31840, 5284.96), (2.37680, 10270.8), (2.41460, 22856.3),
        (2.45200, 45850.3), (2.58890, 149902), (2.80730, 323410)],
    'Hiperco 50': [
        (0, 0), (0.29073, 81.17), (0.42871, 106.8), (0.58956, 136.84), (0.79627, 179.91),
        (1.0201, 233.41), (1.1981, 283.71), (1.3989, 344.75), (1.5596, 402.92), (1.7835, 536.64),
        (1.8985, 670.1), (1.9907, 893.8), (2.0544, 1290.4), (2.1184, 2209.8), (2.1477, 3233.7),
        (2.177, 4549), (2.2065, 7297.8), (2.2417, 11554), (2.2712, 18294), (2.289, 25071),
        (2.3126, 36690), (2.341, 62037)],
}

MATERIALS = ['Linear', *BH_CURVES]


def add_iron(material, mu_linear):
    """ Defines the yoke material in the open FEMM document and returns its FEMM name.
        material : one of MATERIALS;  mu_linear : relative permeability used for 'Linear' """
    if material == 'Linear':
        femm.mi_addmaterial('Iron', mu_linear, mu_linear, 0, 0, 0, 0, 0, 1, 0, 0, 0)
        return 'Iron'
    if material not in BH_CURVES:
        raise ValueError(f"Unknown yoke material '{material}' (choose from {MATERIALS})")
    femm.mi_addmaterial(material, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0)
    for b, h in BH_CURVES[material]:
        femm.mi_addbhpoint(material, b, h)
    return material
