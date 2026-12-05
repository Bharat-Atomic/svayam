import os

import femm
import numpy as np


def draw_polygon(pts):
    n = len(pts)
    for i in range(n):
        x1, y1 = pts[i]
        x2, y2 = pts[(i + 1) % n]
        femm.mi_drawline(x1, y1, x2, y2)


def ThreeLens_geometry(z12, z23, Liner_Dia):
    """ Returns the lens cross-section as a list of (name, 'yoke'|'coil', [[r, z], ...]) in FEMM mm """

    Z12 = -float(z12)
    Z23 = Z12-float(z23)
    Liner_Dia = float(Liner_Dia)
    PPGap1 = Liner_Dia
    PPGap3 = Liner_Dia
    Yoke_Dist = 20
    Yoke_Thickness = 10
    PPHeight = 40
    PPWidth = 60

    #Condensor Yoke (A1 ... P1)
    r0 = 0.5*Liner_Dia
    rB = r0 + Yoke_Dist + Yoke_Thickness
    cond_yoke = [
        [r0, 0.5*PPGap1],
        [rB, 0.5*PPGap1],
        [rB, 0.5*PPHeight],
        [rB + PPWidth, 0.5*PPHeight],
        [rB + PPWidth, -0.5*PPHeight],
        [rB, -0.5*PPHeight],
        [rB, -0.5*PPGap1],
        [r0, -0.5*PPGap1],
        [r0, -0.5*PPGap1 - Yoke_Thickness],
        [r0 + Yoke_Dist, -0.5*PPGap1 - Yoke_Thickness],
        [r0 + Yoke_Dist, -0.5*PPGap1 - Yoke_Thickness - Yoke_Dist],
        [rB + PPWidth + Yoke_Thickness, -0.5*PPGap1 - Yoke_Thickness - Yoke_Dist],
        [rB + PPWidth + Yoke_Thickness, 0.5*PPGap1 + Yoke_Thickness + Yoke_Dist],
        [r0 + Yoke_Dist, 0.5*PPGap1 + Yoke_Thickness + Yoke_Dist],
        [r0 + Yoke_Dist, 0.5*PPGap1 + Yoke_Thickness],
        [r0, 0.5*PPGap1 + Yoke_Thickness],
    ]
    #Condensor Coil (C' D' E' F')
    cond_coil = [
        [rB + 0.5, 0.5*PPHeight - 0.5],
        [rB + PPWidth - 0.5, 0.5*PPHeight - 0.5],
        [rB + PPWidth - 0.5, -0.5*PPHeight + 0.5],
        [rB + 0.5, -0.5*PPHeight + 0.5],
    ]

    #Objective Yoke (A2 ... P2)
    obj_yoke = [
        [r0+Yoke_Dist, +40],
        [rB+PPWidth+Yoke_Thickness, +40],
        [rB+PPWidth+Yoke_Thickness, +40-Yoke_Thickness-PPHeight-Yoke_Thickness],
        [rB, -82],
        [r0+5, -82],
        [r0, -77],
        [r0, -72],
        [rB, -72],
        [rB+PPWidth, -15.5],
        [rB+PPWidth, +40-Yoke_Thickness],
        [rB, +40-Yoke_Thickness],
        [rB, +40-Yoke_Thickness-PPHeight],
        [r0+5, -72 + PPGap3],
        [r0, -72 + PPGap3],
        [r0, -56],
        [r0+Yoke_Dist, +40-Yoke_Thickness-PPHeight],
    ]
    #Objective Coil
    K2 = [rB, +40-Yoke_Thickness]
    obj_coil = [
        [K2[0]+0.5, K2[1]-0.5],
        [K2[0]-0.5+PPWidth, K2[1]-0.5],
        [K2[0]-0.5+PPWidth, K2[1]-0.5-PPHeight],
        [K2[0]+0.5, K2[1]-0.5-PPHeight],
    ]

    shift = lambda pts, dz: [[r, z + dz] for r, z in pts]
    return [
        ('Condensor 1 Yoke', 'yoke', cond_yoke),
        ('Condensor 1 Coil', 'coil', cond_coil),
        ('Condensor 2 Yoke', 'yoke', shift(cond_yoke, Z12)),
        ('Condensor 2 Coil', 'coil', shift(cond_coil, Z12)),
        ('Objective Yoke', 'yoke', shift(obj_yoke, Z23)),
        ('Objective Coil', 'coil', shift(obj_coil, Z23)),
    ]


def ThreeLens_Brz_data(z12, z23, ncoil, ic1, ic2, ic3, Liner_Dia):
    
    try:
        femm.openfemm(1)
        femm.newdocument(0)
        femm.mi_probdef(0,'millimeters','axi',1e-8)
        #femm.mi_smartmesh(1)
        
        ####### Setting up the geometry (All dimensions are in mm) #############
        femm.mi_addnode(0,0) #Origin
        
     
        # Z12 = -125
        # Z23 = -250
        # ncoil = 2500
        # ic1 = 0.25
        # ic2 = -0.25
        # ic3 = 0.25
        # Liner_Dia = 6
        # Yoke_Dist = 20
        # Yoke_Thickness = 10
        # PPHeight = 40
        # PPWidth = 60
        # PPGap1 = Liner_Dia
        # PPGap2 = Liner_Dia
        # PPGap3 = Liner_Dia

        Z12 = -float(z12)
        Z23 = Z12-float(z23)
        ncoil = float(ncoil)
        ic1 = float(ic1)
        ic2 = float(ic2)
        ic3 = float(ic3)
        Liner_Dia = float(Liner_Dia)
        PPGap1 = Liner_Dia
        #PPGap2 = Liner_Dia
        PPGap3 = Liner_Dia
        Yoke_Dist = 20
        Yoke_Thickness = 10
        PPHeight = 40
        PPWidth = 60


    #Yoke
        A1 = [0.5*Liner_Dia, 0.5*PPGap1]
        B1 = [0.5*Liner_Dia + Yoke_Dist + Yoke_Thickness, +0.5*PPGap1]
        C1 = [0.5*Liner_Dia + Yoke_Dist + Yoke_Thickness, +0.5*PPHeight]
        D1 = [0.5*Liner_Dia + Yoke_Dist + Yoke_Thickness + PPWidth, +0.5*PPHeight]
        E1 = [0.5*Liner_Dia + Yoke_Dist + Yoke_Thickness + PPWidth, -0.5*PPHeight]
        F1 = [0.5*Liner_Dia + Yoke_Dist + Yoke_Thickness,-0.5*PPHeight]
        G1 = [0.5*Liner_Dia + Yoke_Dist + Yoke_Thickness,-0.5*PPGap1]
        H1 = [0.5*Liner_Dia, -0.5*PPGap1]
        I1 = [0.5*Liner_Dia, -0.5*PPGap1 - Yoke_Thickness]
        J1 = [0.5*Liner_Dia + Yoke_Dist, -0.5*PPGap1 - Yoke_Thickness]
        K1 = [0.5*Liner_Dia + Yoke_Dist,  -0.5*PPGap1 - Yoke_Thickness - Yoke_Dist]
        L1 = [0.5*Liner_Dia + Yoke_Dist + Yoke_Thickness + PPWidth + Yoke_Thickness, -0.5*PPGap1 - Yoke_Thickness - Yoke_Dist]
        M1 = [0.5*Liner_Dia + Yoke_Dist + Yoke_Thickness + PPWidth + Yoke_Thickness, +0.5*PPGap1 + Yoke_Thickness + Yoke_Dist]
        N1 = [0.5*Liner_Dia + Yoke_Dist, +0.5*PPGap1 + Yoke_Thickness + Yoke_Dist]
        O1 = [0.5*Liner_Dia + Yoke_Dist, +0.5*PPGap1 + Yoke_Thickness]
        P1 = [0.5*Liner_Dia, +0.5*PPGap1 + Yoke_Thickness]
        
        
        for name, kind, pts in ThreeLens_geometry(z12, z23, Liner_Dia):
            draw_polygon(pts)

        #Objective lens
        #Objective Yoke
        A2 = [0.5*Liner_Dia+Yoke_Dist, +40]
        B2 = [0.5*Liner_Dia+Yoke_Dist+Yoke_Thickness+PPWidth+Yoke_Thickness,+40]
        C2 = [0.5*Liner_Dia+Yoke_Dist+Yoke_Thickness+PPWidth+Yoke_Thickness, 
              +40-Yoke_Thickness-PPHeight-Yoke_Thickness]
        D2 = [0.5*Liner_Dia+Yoke_Dist+Yoke_Thickness, -82]
        E2 = [0.5*Liner_Dia+5, -82]
        F2 = [0.5*Liner_Dia, -77]
        G2 = [0.5*Liner_Dia, -72]
        H2 = [0.5*Liner_Dia+Yoke_Dist+Yoke_Thickness, -72]
        I2 = [0.5*Liner_Dia+Yoke_Dist+Yoke_Thickness+PPWidth, -15.5]
        J2 = [0.5*Liner_Dia+Yoke_Dist+Yoke_Thickness+PPWidth, +40-Yoke_Thickness]
        K2 = [0.5*Liner_Dia+Yoke_Dist+Yoke_Thickness, +40-Yoke_Thickness]
        L2 = [0.5*Liner_Dia+Yoke_Dist+Yoke_Thickness, +40-Yoke_Thickness-PPHeight]
        M2 = [0.5*Liner_Dia+5, -72 + PPGap3]
        N2 = [0.5*Liner_Dia, -72 + PPGap3]
        O2 = [0.5*Liner_Dia, -56]
        P2 = [0.5*Liner_Dia+Yoke_Dist, +40-Yoke_Thickness-PPHeight]
        
        #Make Open Area Boundary Condition
        femm.mi_makeABC()
    
    
        # Add block labels, one to each the steel, coil, and air regions.
        #Condensor#1
           
        femm.mi_addblocklabel(G1[0]+0.5*PPWidth,0.5*(A1[1]+H1[1]));   # Coil
        femm.mi_addblocklabel(G1[0]+0.5*PPWidth,G1[1]+0.55*(PPHeight+Yoke_Thickness));   # Yoke
        #Condensor#2
        
        femm.mi_addblocklabel(G1[0]+0.5*PPWidth,0.5*(A1[1]+H1[1])+Z12);   # Coil
        femm.mi_addblocklabel(G1[0]+0.5*PPWidth,G1[1]+0.55*(PPHeight+Yoke_Thickness)+Z12);   # Yoke
        #Objective
        
        femm.mi_addblocklabel(L2[0]+0.5*PPWidth,L2[1]+0.5*PPHeight+Z23);   # Coil
        femm.mi_addblocklabel(L2[0]+0.5*PPWidth,L2[1]+PPHeight+0.5*Yoke_Thickness+Z23);   # Yoke
        femm.mi_addblocklabel(G1[0]+0.5*PPWidth,0.5*(A1[1]+H1[1])+100); # Air
        #femm.mi_addblocklabel(35,-195);#Air
        
        #Add Material
        femm.mi_addmaterial('Air', 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0);
        femm.mi_addmaterial('Coil', 1, 1, 0, 0, 58, 0, 0, 1, 3, 0, 0, 1, 0.9);#5588);
        femm.mi_addmaterial('LinearIron', 2100, 2100, 0, 0, 0, 0, 0, 1, 0, 0, 0);
        femm.mi_addmaterial('Iron', 2100, 2100, 0, 0, 0, 0, 0, 1, 0, 0, 0);
        
        # A set of points defining the BH curve is then specified.
        bdata = [ 0.,0.3,0.8,1.12,1.32,1.46,1.54,1.62,1.74,1.87,1.99,2.046,2.08];
        hdata = [ 0, 40, 80, 160, 318, 796, 1590, 3380, 7960, 15900, 31800, 55100, 79600];
        for n in range(0,len(bdata)):
            femm.mi_addbhpoint('Iron', bdata[n],hdata[n]);
        
        # Add a "circuit property" so that we can calculate the properties of the
        # coil as seen from the terminals.
        femm.mi_addcircprop('icoil1', ic1, 1); #20Amp & 1->Series
        femm.mi_addcircprop('icoil2', ic2, 1); #20Amp & 1->Series
        femm.mi_addcircprop('icoil3', ic3, 1); #20Amp & 1->Series
        
        
        
        # Apply the materials to the appropriate block labels
        femm.mi_selectlabel(G1[0]+0.5*PPWidth,G1[1]+0.55*(PPHeight+Yoke_Thickness));
        femm.mi_setblockprop('Iron', 0, 1, '<None>', 0, 0, 0);
        femm.mi_clearselected()
           
        femm.mi_selectlabel(G1[0]+0.5*PPWidth,0.5*(A1[1]+H1[1]));
        femm.mi_setblockprop('Coil', 0, 2, 'icoil1', 0, 0, ncoil);
        femm.mi_clearselected()
        femm.mi_selectlabel(G1[0]+0.5*PPWidth,G1[1]+0.55*(PPHeight+Yoke_Thickness)+Z12);
        femm.mi_setblockprop('Iron', 0, 1, '<None>', 0, 0, 0);
        femm.mi_clearselected()
        femm.mi_selectlabel(G1[0]+0.5*PPWidth,0.5*(A1[1]+H1[1])+Z12);
        femm.mi_setblockprop('Coil', 0, 2, 'icoil2', 0, 0, ncoil);
        femm.mi_clearselected()
        femm.mi_selectlabel(L2[0]+0.5*PPWidth, L2[1]+PPHeight+0.5*Yoke_Thickness+Z23);
        femm.mi_setblockprop('Iron', 0, 1, '<None>', 0, 0, 0);
        femm.mi_clearselected()
        femm.mi_selectlabel(L2[0]+0.5*PPWidth, L2[1]+0.5*PPHeight+Z23);
        femm.mi_setblockprop('Coil', 0, 2, 'icoil3', 0, 0, ncoil);
        femm.mi_clearselected()
        femm.mi_selectlabel(G1[0]+0.5*PPWidth,0.5*(A1[1]+H1[1])+100);
        femm.mi_setblockprop('Air', 0, 2, '<None>', 0, 0, 0);
        femm.mi_clearselected()
        #femm.mi_selectlabel(35,-195);
        #femm.mi_setblockprop('Air', 0, 5, '<None>', 0, 0, 0);
        #femm.mi_clearselected()
        
        # Now, the finished input geometry can be displayed.
        #femm.mi_zoomnatural()
        
        femm.mi_saveas('BField.fem')
        
        # Now,analyze the problem and load the solution when the analysis is finished
        femm.mi_showmesh()
        #print('224')
        femm.mi_analyze()
        #print('226')
        femm.mi_loadsolution()        
        #print('228')
        #Plot the results along a line using
        # =============================================================================
        # zee=[]
        # bee=[]
        # fname = 'BField_NI1250_Single Lens.txt'
        # d = np.loadtxt(fname,delimiter='\t',skiprows=3)
        # =============================================================================
        
        zee1 = -500
        zee2 = 200
        nzee = int((zee2-zee1)*2 + 1)
        print(zee1, zee2, nzee)
        zee = np.linspace(zee1, zee2, nzee)
        ree1 = 0.0
        ree2 = 10.0
        nree = int((ree2-ree1)*20 + 1)
        print(ree1, ree2, nree)
        ree = np.linspace(ree1, ree2, nree)
        R,Z = np.meshgrid(ree,zee)
        Br = np.zeros((nree,nzee))
        Bz = np.zeros((nree,nzee))
        data = np.array([])
        
        for i in range(len(zee)):
            for j in range(len(ree)):
                B = femm.mo_getb(ree[j], zee[i])
                Br[j,i] = B[0]
                Bz[j,i] = B[1]
                d = np.array([ree[j], zee[i], B[0], B[1]])
                data = np.append(data,d)
        
        data = np.reshape(data,(-1,4))
        #print(np.shape(data))
        
        os.chdir(os.path.dirname(os.path.abspath(__file__)))
        ofn = 'ThreeLens_BField_data.npy'
        np.save(ofn,data)#,delimiter=',')
        print(ofn + ' is saved !!')
        
        # Optional: Uncomment to automatically close FEMM when done
        femm.closefemm()
            #return data
        
    except ValueError:
        print("Error: Input was not a valid number")



#Brz_data(z12, z23, ncoil, ic1, ic2, ic3, Liner_Dia)
