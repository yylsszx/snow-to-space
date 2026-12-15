// Sub-cell geometry on the two sides of the excavation. Each entry describes
// a sloping fin from A to B and its half width at each end. The second field
// stores exposure of bedrock to the prevailing wind, not surface colour.
inline float fin(float2 p,float2 a,float2 b,float2 widths){
    float2 d=b-a;
    float f=saturate(dot(p-a,d)/dot(d,d));
    return 1.f-length(p-(a+d*f))/mix(widths.x,widths.y,f);
}
#define FIN(ax,ay,bx,by,wa,wb) fin(q,float2(ax,ay),float2(bx,by),float2(wa,wb))
inline float divideMix(float2 p){
    float x=ss(183.f,834.f,p.x);
    float south=ss(mix(-971.f,-331.f,x),mix(-1106.f,-593.f,x),p.y);
    float west=ss(-1681.f,-1937.f,p.x)*ss(998.f,576.f,p.y);
    return max(south,west)*ss(2837.f,2143.f,abs(p.x))*ss(2896.f,2113.f,abs(p.y));
}
inline float2 easternBasin(float2 p){
    float rock=-122.f,ice=-122.f;
#define CUT(a,b,c,d,e,f) rock=max(rock,faceMargin(p,float2(a,b),float2(c,d),float2(e,f)))
#define ICE(a,b,c,d,e,f) ice=max(ice,faceMargin(p,float2(a,b),float2(c,d),float2(e,f)))
    if(p.y> -965.f){
        ICE(887,-477,983,-471,928,-642);
        ICE(752,-672,941,-529,901,-803);
        ICE(748,-715,896,-845,711,-861);
        ICE(679,-760,792,-931,678,-894);
        ICE(985,-596,1147,-609,1113,-729);
        ICE(1074,-594,1238,-538,1174,-779);
        ICE(1326,-521,1478,-391,1372,-554);
        ICE(1427,-472,1655,-327,1562,-583);
        ICE(1391,-489,1528,-481,1447,-598);
        ICE(1533,-374,1692,-342,1672,-634);
        ICE(1672,-378,1804,-419,1674,-611);
        CUT(911,-389,956,-435,911,-512);
        CUT(1047,-467,1182,-413,1114,-549);
        CUT(1142,-594,1256,-469,1194,-581);
        CUT(1187,-641,1241,-572,1209,-694);
        CUT(1236,-604,1317,-636,1331,-707);
        CUT(1241,-594,1412,-587,1318,-625);
        CUT(1326,-628,1456,-582,1431,-634);
        CUT(1393,-496,1502,-563,1472,-534);
        CUT(1368,-501,1357,-549,1311,-585);
        CUT(1547,-410,1538,-561,1582,-493);
        CUT(1596,-418,1627,-623,1662,-505);
        CUT(1643,-541,1603,-682,1572,-565);
        CUT(1353,-586,1387,-669,1322,-633);
        CUT(908,-613,1024,-784,933,-731);
        CUT(1018,-618,1081,-704,1022,-651);
        CUT(808,-672,922,-763,849,-746);
        CUT(787,-758,865,-850,909,-841);
        CUT(667,-851,778,-888,735,-948);
        CUT(992,-792,1099,-878,941,-885);
    }
    if(p.y< -518.f){
        ICE(1185,-741,1332,-669,1191,-876);
        ICE(1103,-890,1214,-893,1169,-1056);
        ICE(1196,-889,1011,-1213,851,-1102);
        ICE(880,-1166,971,-1063,1037,-1188);
        ICE(821,-1161,978,-1141,947,-1273);
        ICE(661,-1101,804,-1166,706,-1245);
        ICE(631,-1196,741,-1058,682,-1050);
        ICE(412,-946,587,-1014,379,-1107);
        ICE(191,-1007,414,-1038,272,-1122);
        ICE(439,-1026,351,-1157,305,-1061);
        CUT(1223,-751,1287,-692,1224,-804);
        CUT(1239,-717,1238,-781,1277,-726);
        CUT(1191,-772,1156,-852,1199,-809);
        CUT(1054,-915,1144,-922,1053,-957);
        CUT(1116,-938,1169,-852,1123,-998);
        CUT(1134,-965,1190,-989,1139,-1064);
        CUT(1007,-1045,1096,-1053,1031,-1071);
        CUT(976,-1097,1092,-1082,1028,-1118);
        CUT(985,-1143,1080,-1122,1023,-1158);
        CUT(841,-1112,877,-1139,950,-1169);
        CUT(884,-1166,970,-1191,836,-1186);
        CUT(908,-1214,1014,-1219,881,-1248);
        CUT(699,-949,841,-881,778,-984);
        CUT(538,-1051,668,-1073,634,-1016);
        CUT(384,-1039,515,-1078,514,-1027);
        CUT(246,-1127,373,-1113,314,-1139);
        ICE(1655,-752,1824,-637,1691,-902);
        ICE(1643,-753,1718,-787,1511,-998);
        ICE(1479,-767,1599,-691,1566,-888);
        ICE(1492,-963,1586,-1037,1348,-1209);
        ICE(1390,-1137,1473,-1108,1347,-1324);
        ICE(1481,-1031,1378,-1349,1518,-1146);
        ICE(1537,-889,1651,-977,1533,-1281);
        ICE(1514,-1159,1648,-1088,1522,-1388);
        ICE(1414,-1289,1631,-1141,1501,-1507);
        ICE(1317,-1456,1442,-1304,1499,-1512);
        ICE(1318,-1412,1521,-1485,1218,-1727);
        ICE(1286,-1521,1338,-1533,1086,-1804);
        ICE(1214,-1612,1388,-1516,1112,-1944);
        CUT(1633,-765,1662,-762,1651,-837);
        CUT(1704,-759,1690,-822,1747,-777);
        CUT(1628,-857,1587,-891,1634,-985);
        CUT(1634,-1021,1686,-1083,1593,-1199);
        CUT(1661,-1097,1614,-1054,1680,-1122);
        CUT(1616,-1073,1593,-1174,1663,-1141);
        CUT(1547,-1152,1611,-1147,1643,-1210);
        CUT(1487,-1093,1481,-1049,1446,-1129);
        CUT(1463,-1180,1342,-1361,1413,-1224);
        CUT(1574,-1142,1526,-1216,1453,-1174);
        CUT(1281,-1406,1374,-1529,1437,-1594);
        CUT(1374,-1534,1543,-1499,1423,-1557);
        CUT(1424,-1548,1569,-1457,1481,-1456);
        CUT(1458,-1471,1538,-1419,1494,-1383);
        CUT(1222,-1604,1328,-1547,1230,-1641);
        CUT(1277,-1577,1284,-1655,1162,-1718);
        CUT(1142,-1726,1261,-1693,1129,-1777);
        CUT(1082,-1849,1223,-1768,1171,-1814);
    }
#undef CUT
#undef ICE
    return float2(rock,ice);
}
inline float2 iceDivides(float2 p,Volume vol){
    float3 wet=turbulence(vol,float3(p*.00488f,21.6f));
    float3 low=turbulence(vol,float3(p*.0176f,8.2f));
    float3 k=turbulence(vol,float3(p*.0371f,4.89f));
    float route=fbm(vol,float3(p*.0226f,18.233f),5,.571f);
    float2 q=p+82.f*wet.xy+42.f*low.zy+13.7f*k.xy+8.f*route;
    float bed=-8.f;
    float cut=-8.f;
    float lea=-8.f;
    float split=-8.f;
#define PEAK(a,b,c,d,r,s) bed=max(bed,FIN(a,b,c,d,r,s))
#define SPUR(a,b,c,d,r,s) lea=max(lea,FIN(a,b,c,d,r,s))
#define SPLIT(a,b,c,d,r,s) split=max(split,FIN(a,b,c,d,r,s))
#define PASS(a,b,c,d,r,s) cut=max(cut,FIN(a,b,c,d,r,s))
    if(p.x>=493.f && p.x<2641.f){
        // Fan of snow-filled cuts which ends on the eastern moraine.
        PEAK(1187,-389,1317,-554,148,101);
        PEAK(1217,-519,1113,-598,124,49);
        PEAK(1263,-578,1338,-682,89,36);
        PEAK(1274,-543,1462,-460,103,156);
        PEAK(1480,-488,1537,-608,124,55);
        PEAK(1560,-433,1618,-548,143,42);
        PEAK(1727,-406,1616,-654,77,28);
        SPUR(1216,-574,1364,-702,19,39);
        SPUR(1312,-561,1393,-651,17,28);
        SPUR(1453,-556,1498,-655,17,26);
        SPUR(1538,-488,1569,-656,28,19);
        SPUR(1434,-499,1471,-599,17,6);
        PEAK(1067,-584,947,-424,94,44);
        PEAK(1148,-812,893,-1139,83,47);
        PEAK(964,-980,789,-1144,89,88);
        PEAK(1178,-723,1271,-656,66,83);
        PEAK(1146,-829,1112,-1059,69,47);
        PEAK(1191,-796,1303,-854,32,26);
        PEAK(938,-813,901,-923,46,29);
        SPUR(1099,-859,1091,-1082,15,37);
        SPUR(1009,-1071,936,-1164,19,31);
        SPUR(1018,-1021,962,-1089,17,14);
        SPUR(1209,-1009,1059,-1209,13,58);
        SPUR(1089,-814,1014,-966,22,36);
        PEAK(646,-982,813,-947,94,87);
        PEAK(730,-801,822,-958,65,39);
        PEAK(1201,-1179,1047,-1536,18,57);
        PASS(1362,-733,1244,-1344,92,163);
        PASS(1283,-989,1481,-770,123,74);
        PASS(1073,-1435,860,-1799,136,128);
        PASS(1032,-1173,851,-1418,96,47);
        PEAK(1387,-848,1291,-1379,31,42);
        PEAK(1441,-863,1354,-1179,31,12);
        PEAK(1517,-872,1423,-1109,39,11);
        PEAK(1703,-704,1539,-947,163,103);
        PEAK(1559,-1024,1452,-1350,109,117);
        PEAK(1434,-1410,1282,-1567,96,58);
        PEAK(1462,-1484,1104,-1875,68,98);
        PEAK(1267,-1616,1106,-1769,109,112);
        PEAK(1172,-1734,855,-2198,107,62);
        PEAK(1796,-453,1747,-617,81,94);
        SPUR(1649,-801,1569,-1107,41,53);
        SPUR(1706,-781,1660,-904,28,33);
        SPUR(1642,-897,1654,-1011,41,34);
        SPUR(1426,-1412,1526,-1331,19,31);
        SPUR(1337,-1559,1491,-1511,22,41);
        SPUR(1227,-1623,1309,-1691,24,19);
        SPUR(1107,-1689,1179,-1759,16,21);
        SPUR(1113,-1771,945,-2018,21,44);
        PASS(1731,-1037,1832,-1767,161,374);
        PASS(1647,-1092,1645,-1406,129,73);
        PASS(1567,-1720,1441,-1905,87,93);
        PEAK(1931,-962,1700,-1484,57,19);
        PEAK(1601,-1647,1945,-2178,21,109);
        PEAK(1383,-2137,1483,-2848,37,174);
        PEAK(1875,-1107,2123,-852,116,139);
        SPLIT(1476,-441,1387,-539,102,51);
        SPLIT(1121,-734,1199,-635,49,53);
    }
    if(p.y< -663.f && p.x> -2377.f && p.x<1063.f){
        PEAK(282,-1086,434,-1098,61,47);
        PEAK(147,-1082,36,-1531,26,62);
        PEAK(398,-1107,196,-1682,54,93);
        PEAK(476,-1404,123,-1923,46,97);
        PEAK(591,-1072,583,-1479,74,62);
        PEAK(714,-1139,650,-1587,72,62);
        PEAK(83,-1731,79,-2172,67,44);
        PEAK(-201,-1666,33,-1916,44,87);
        PEAK(-683,-1192,-497,-1781,92,139);
        PEAK(-623,-1709,-811,-2153,98,96);
        PEAK(-1321,-1397,-890,-2511,42,83);
        PEAK(-1268,-1934,-1634,-2137,29,83);
        SPUR(301,-1027,386,-1152,37,32);
        SPUR(356,-1260,239,-1514,19,23);
        SPUR(551,-1088,562,-1238,22,47);
        SPUR(494,-1394,334,-1531,23,19);
        SPUR(217,-1613,81,-1781,31,48);
        SPUR(168,-1811,187,-2092,23,32);
        SPUR(-691,-1583,-487,-1948,37,74);
        SPUR(-678,-1229,-481,-1410,23,68);
        PASS(-126,-1191,-146,-1906,222,131);
        PASS(-809,-1371,-1037,-2027,111,172);
        PASS(748,-1389,513,-1994,161,112);
        PASS(481,-1547,499,-1758,175,62);
    }
    if(p.x< -963.f){
        PEAK(-1792,-772,-2213,-1099,136,112);
        PEAK(-1834,-987,-2019,-1431,192,107);
        PEAK(-1901,-1360,-2491,-1832,99,64);
        PEAK(-1626,-620,-1714,-1168,93,117);
        PEAK(-1896,-1217,-1563,-1291,78,33);
        PEAK(-2223,-923,-2133,-1386,84,38);
        PEAK(-2431,-1275,-2716,-1842,42,72);
        SPUR(-1714,-826,-1961,-1016,26,31);
        SPUR(-1793,-1051,-2032,-1324,24,45);
        SPUR(-1923,-1331,-2368,-1594,39,78);
        SPUR(-2176,-1376,-2274,-1469,49,37);
        PEAK(-2259,875,-2213,20,47,53);
        PEAK(-2342,684,-2373,121,73,32);
        PEAK(-2232,-36,-1937,-241,74,18);
        PEAK(-2053,374,-2031,-523,21,47);
        PEAK(-2166,364,-1898,69,88,52);
        PEAK(-2199,213,-2269,-744,24,12);
        PEAK(-2321,803,-2064,569,73,26);
        PEAK(-2296,633,-2109,462,54,25);
        PASS(-1991,-86,-1929,572,109,104);
        PASS(-2086,109,-2234,463,81,73);
        PEAK(-1827,421,-1763,752,55,47);
        PEAK(-1602,582,-1853,918,106,49);
        PEAK(-2031,-771,-1778,-771,62,103);
    }
#undef PEAK
#undef SPUR
#undef PASS
#undef SPLIT
    float r=length(p);
    float rock=ss(-.47f,.776f,lea+.826f*route+.393f*wet.x+.511f*k.z);
    float mountain=ss(-.673f,.974f,bed+.38f*wet.y+.486f*route+.411f*k.z);
    float ice=ss(-.74f,.026f,split)+.21f*mountain;
    float shade=ss(-.721f,.994f,cut+.286f*low.z);
    float exposed=mountain*(1.f-.748f*rock);
    float slope=ss(-1687.f,-966.f,p.x)*ss(912.f,418.f,p.x);
    float bare=exposed*(1.f-.371f*slope)+.116f*ice-.212f*rock-.11f*shade;
    float h=22.f*max(0.f,bed)+13.f*max(0.f,lea)+9.f*ice-21.f*shade;
    h+=ss(1048.f,1461.f,r)*(11.f*route+9.f*k.z+12.f*low.r);
    float2 apex=p.x< -982.f?float2(-1734,-894):p.y> -696.f?float2(1312,-556):
        p.x<102.f?float2(-412,-2019):p.x<816.f?float2(553,-1403):
        p.x<1316.f?float2(949,-1151):float2(1493,-1417);
    float2 gap=p-apex+20.f*low.xz+11.f*k.xy;
    float radius=length(gap);
    float3 fluted=float3(gap*7.31f/max(66.f,radius),radius*.00433f+11.13f);
    float streak=fbm(vol,fluted+wet*.721f+low*.163f,5,.54f);
    h+=19.f*streak;
    bare+=streak*.136f;
    if(p.x>89.f&&p.x<1968.f){
        float2 ledge=easternBasin(p+21.f*low.xz+13.f*k.xy+9.f*wet.yz);
        float rake=ss(-12.f,9.f,ledge.x+18.f*route+11.f*k.y);
        float drape=ss(-14.f,17.f,ledge.y+21.f*streak+14.f*k.z);
        float spall=ss(-11.f,21.f,ledge.x+12.f*streak);
        bare=mix(bare,.862f+.23f*route,.844f*drape);
        bare=mix(bare,-.223f+.156f*k.y,.811f*rake);
        h+=12.f*drape-13.f*spall-3.f*rake;
    }
    return float2(h,bare);
}
inline float2 westCornice(float2 p){
    float shadow=-129.f,cap=-129.f;
#define CUT(a,b,c,d,e,f) shadow=max(shadow,faceMargin(p,float2(a,b),float2(c,d),float2(e,f)))
#define ICE(a,b,c,d,e,f) cap=max(cap,faceMargin(p,float2(a,b),float2(c,d),float2(e,f)))
    if(p.y> -112.f){
        // Northern rock shelf is under a bank of wind-carved snow.
        ICE(-1802,275,-1744,367,-1618,398);
        ICE(-1743,273,-1786,123,-1716,133);
        ICE(-1758,247,-1579,181,-1654,63);
        ICE(-1713,204,-1521,164,-1548,41);
        ICE(-1676,147,-1566,191,-1547,-12);
        ICE(-1627,164,-1528,113,-1584,-1);
        ICE(-1793,213,-1593,-39,-1751,-169);
        ICE(-1744,111,-1637,-12,-1724,-183);
        ICE(-1590,347,-1498,523,-1506,369);
        ICE(-1527,365,-1445,451,-1401,560);
        ICE(-1605,578,-1511,752,-1457,673);
        ICE(-1501,382,-1445,473,-1457,397);
        ICE(-1421,427,-1368,473,-1426,392);
        ICE(-1321,379,-1262,296,-1291,241);
        ICE(-1472,92,-1417,42,-1473,-4);
        ICE(-1411,93,-1338,36,-1364,-73);
        ICE(-1404,-97,-1387,20,-1327,-36);
        ICE(-1212,213,-1174,96,-1220,147);
        CUT(-1732,264,-1751,214,-1491,164);
        CUT(-1747,246,-1683,263,-1721,192);
        CUT(-1654,271,-1598,181,-1513,226);
        CUT(-1662,229,-1636,185,-1458,155);
        CUT(-1538,191,-1403,129,-1352,96);
        CUT(-1571,179,-1323,113,-1371,64);
        CUT(-1631,283,-1549,248,-1233,245);
        CUT(-1567,411,-1538,293,-1463,376);
        CUT(-1498,385,-1436,161,-1460,332);
        CUT(-1540,156,-1514,48,-1403,-77);
        CUT(-1592,33,-1522,-29,-1552,-99);
        CUT(-1590,9,-1601,-86,-1494,-132);
        CUT(-1344,239,-1286,279,-1251,153);
        CUT(-1251,257,-1139,115,-1141,30);
        CUT(-1221,31,-1101,81,-1111,-113);
        CUT(-1216,364,-1155,401,-1117,327);
    }
    if(p.y<61.f){
        ICE(-1626,-129,-1537,-47,-1564,-121);
        ICE(-1500,-86,-1437,-142,-1462,-162);
        ICE(-1498,-148,-1451,-271,-1482,-303);
        ICE(-1499,-347,-1454,-311,-1402,-424);
        ICE(-1497,-313,-1461,-473,-1392,-481);
        ICE(-1497,-358,-1441,-322,-1482,-428);
        ICE(-1716,-481,-1694,-351,-1651,-314);
        ICE(-1661,-452,-1582,-559,-1623,-429);
        ICE(-1781,-558,-1666,-438,-1648,-574);
        ICE(-1689,-675,-1587,-898,-1556,-575);
        ICE(-1641,-637,-1567,-529,-1594,-739);
        ICE(-1484,-472,-1394,-648,-1382,-569);
        ICE(-1426,-557,-1250,-991,-1367,-752);
        ICE(-1563,-749,-1451,-978,-1498,-824);
        ICE(-1302,-34,-1251,-93,-1294,-201);
        ICE(-1098,-43,-1147,-129,-1117,-144);
        ICE(-1134,-139,-1095,-286,-1056,-279);
        ICE(-1101,-241,-1031,-352,-1044,-301);
        CUT(-1587,-115,-1502,-41,-1537,-193);
        CUT(-1619,-94,-1548,-118,-1561,-292);
        CUT(-1609,-168,-1549,-132,-1624,-243);
        CUT(-1499,-173,-1387,-185,-1351,-316);
        CUT(-1488,-230,-1443,-277,-1481,-333);
        CUT(-1661,-314,-1449,-314,-1584,-296);
        CUT(-1643,-328,-1701,-479,-1566,-361);
        CUT(-1667,-352,-1467,-422,-1499,-347);
        CUT(-1612,-365,-1463,-387,-1568,-408);
        CUT(-1627,-381,-1667,-575,-1587,-535);
        CUT(-1593,-368,-1591,-487,-1527,-623);
        CUT(-1472,-458,-1416,-464,-1386,-583);
        CUT(-1476,-517,-1363,-546,-1304,-756);
        CUT(-1518,-717,-1454,-631,-1312,-861);
        CUT(-1588,-561,-1537,-624,-1561,-881);
        CUT(-1631,-632,-1541,-706,-1642,-724);
        CUT(-1396,-147,-1318,-275,-1346,-434);
        CUT(-1322,-189,-1244,-354,-1252,-526);
        CUT(-1158,-139,-1144,-66,-1193,-269);
        CUT(-1115,0,-1094,-203,-1084,-58);
        CUT(-1077,-79,-1038,-260,-1017,-34);
    }
#undef CUT
#undef ICE
    return float2(shadow,cap);
}
inline float2 plateauDetail(float2 p,Volume vol,float detail,float frost,float scratch){
    float3 warp=turbulence(vol,float3(p*.022f,7.2f));
    float3 flow=turbulence(vol,float3(p*.007f,14.51f));
    float2 q=p+24.f*warp.xy+27.f*flow.xy+float2(13.f*detail,10.f*frost);
    float3 s=float3(p*.041f,2.7f)+.327f*warp;
    float sandstone=fbm(vol,s,5,.53f);
    float splinters=fbm(vol,float3((p.x-.48f*p.y)*.104f,(p.y+.21f*p.x)*.063f,3.91f),4,.627f);
    float chips=.89f*detail+.78f*sandstone+.58f*frost+.64f*splinters+.29f*scratch;
    float exposure=-.3f;
    float delta=0.f;
    if(p.x>590.f && p.y> -1200.f && p.y<1170.f){
        float m=-2.f;
        if(q.y>200.f){
            m=max(m,FIN(953,612,1031,508,12,32));
            m=max(m,FIN(1018,552,1102,497,20,13));
            m=max(m,FIN(947,381,1009,436,11,19));
            m=max(m,FIN(1077,425,1124,387,11,18));
            m=max(m,FIN(1028,347,1083,213,12,16));
            m=max(m,FIN(1138,292,1155,199,11,7));
            m=max(m,FIN(1218,482,1239,400,18,38));
            m=max(m,FIN(1220,458,1294,559,22,11));
            m=max(m,FIN(1246,377,1266,337,26,14));
            m=max(m,FIN(1306,438,1427,414,11,6));
            m=max(m,FIN(1351,370,1432,343,13,28));
            m=max(m,FIN(1381,303,1463,219,13,29));
            m=max(m,FIN(1284,294,1356,225,15,19));
            m=max(m,FIN(1149,502,1193,530,14,8));
        }
        if(q.y<282.f && q.y> -151.f){
            m=max(m,FIN(981,171,1035,49,8,13));
            m=max(m,FIN(1104,172,1143,-52,12,16));
            m=max(m,FIN(1159,141,1202,39,9,11));
            m=max(m,FIN(1125,95,1189,11,23,13));
            m=max(m,FIN(1058,12,1085,-115,12,10));
            m=max(m,FIN(1263,132,1208,14,10,8));
            m=max(m,FIN(1299,124,1402,-78,9,10));
            m=max(m,FIN(1330,96,1362,-2,19,33));
            m=max(m,FIN(1341,-9,1378,-68,19,16));
            m=max(m,FIN(1212,270,1219,221,9,7));
            m=max(m,FIN(1315,208,1236,177,10,5));
        }
        if(q.y< -17.f){
            m=max(m,FIN(973,-189,1019,-265,11,24));
            m=max(m,FIN(986,-238,975,-350,21,26));
            m=max(m,FIN(1105,-233,1062,-316,8,13));
            m=max(m,FIN(1116,-214,1154,-171,21,9));
            m=max(m,FIN(1166,-223,1132,-319,14,21));
            m=max(m,FIN(1223,-128,1201,-164,13,7));
            m=max(m,FIN(1198,-325,1226,-265,24,11));
            m=max(m,FIN(1241,-245,1263,-361,9,14));
            m=max(m,FIN(1293,-207,1361,-188,16,9));
            m=max(m,FIN(1381,-203,1356,-286,23,21));
            m=max(m,FIN(1363,-92,1393,-170,12,16));
            m=max(m,FIN(1424,-245,1542,-331,8,23));
            m=max(m,FIN(1117,-441,1221,-381,15,12));
            m=max(m,FIN(1395,-481,1357,-415,15,7));
            m=max(m,FIN(1240,-584,1372,-627,17,18));
        }
        float region=ss(1669.f,1274.f,q.x)*ss(981.f,733.f,abs(q.y));
        float grit=.77f+(.39f*ss(1281.f,991.f,q.x)+.18f*ss(141.f,-422.f,q.y));
        float exposed=max(-.436f+.137f*grit,.284f*m-.169f)+chips*.491f*grit;
        exposure=mix(-.416f+.447f*chips,exposed,ss(.01f,.51f,region));
        delta=22.f*max(0.f,m)+21.f*max(0.f,.46f+.43f*m)+4.f*chips;
    } else if(p.x< -571.f){
        float y=q.y;
        float crest=-1661.f+.244f*(y+465.f)-.131f*max(0.f,y+153.f);
        crest-=86.f*g((y+664.f)/86.f)+48.f*g((y-186.f)/72.f);
        crest+=32.f*g((y-48.f)/85.f)+16.f*g((y+294.f)/88.f);
        float d=q.x-crest-48.f*g((y+501.f)/220.f)+35.f*g((y+117.f)/106.f);
        float shoulder=max(0.f,1.f-max(-d*.0051f,d*.0191f));
        float2 block=westCornice(p+9.f*warp.xy+13.f*flow.xy+float2(6.f*scratch,7.f*frost));
        float notch=ss(-9.f,12.f,block.x+11.f*chips);
        float lip=ss(-16.f,11.f,block.y+13.f*chips);
        float spine=FIN(-1499,-115,-1486,-306,5,12);
        spine=max(spine,FIN(-1486,-369,-1437,-445,27,18));
        spine=max(spine,FIN(-1383,45,-1362,-73,17,11));
        spine=max(spine,FIN(-1134,-125,-1094,-317,12,6));
        spine=max(spine,FIN(-1541,381,-1422,548,20,29));
        spine=max(spine,FIN(-1394,402,-1338,483,14,19));
        spine=max(spine,FIN(-1583,625,-1489,716,29,13));
        float ledge=FIN(-1719,217,-1576,133,39,67);
        ledge=max(ledge,FIN(-1646,92,-1548,44,42,31));
        ledge=max(ledge,FIN(-1641,-768,-1593,-593,24,39));
        float wall=max(.57f*spine,.64f*ledge);
        float lit=max(.57f*wall,min(-.023f*d,.79f+min(0.f,(275.f-y)*.006f)));
        lit=min(lit,.77f-(max(-1831.f-q.x,0.f))*.0076f-.69f*g((y-209.f)/42.f)*g((q.x+1744.f)/24.f));
        float vein=g((d+10.f)/39.f)+.63f*g((y+662.f-.23f*d)/29.f);
        exposure=max(-.416f,lit)-.204f+chips*(.326f+.393f*vein);
        float center=g((p.x+1643.f)/108.f)*g((p.y-113.f)/109.f);
        float slope=ss(-1335.f,-1536.f,p.x);
        exposure=max(exposure-.27f*(1.f-slope),.167f*lip+.19f*center+.32f*chips-.37f);
        exposure+=.317f*lip-.237f*notch+.396f*center;
        exposure-=.138f*ss(-1391.f,-1151.f,p.x);
        exposure=min(.77f,exposure);
        float off=ss(-1684.f,-1906.f,p.x+39.f*frost+.024f*p.y);
        exposure+=.416f*off*ss(80.f,-361.f,p.y);
        exposure-=.334f*g((p.x+1667.f)/134.f)*ss(513.f,721.f,p.y);
        delta=21.f*shoulder+15.f*max(0.f,wall)+2.04f*chips;
        delta+=min(12.f,max(0.f,block.y)*.91f)+6.f*lip-9.f*notch-max(0.f,block.x)*.29f;
    }
    float rough=ss(-.34f,.16f,exposure);
    float ribs=fbm(vol,float3((q.x-.313f*q.y)*.0076f,(q.y+.126f*q.x)*.0437f,12.4f)+warp*.19f,4,.524f);
    delta+=14.f*ribs+3.f*splinters;
    return float2(delta+(.45f+.69f*rough)*(4.3f*detail+7.6f*frost+2.15f*scratch),exposure);
}
#undef FIN
inline float heightAt(Image field,float2 p,bool aerialPass);
inline float3 iceFaces(float3 p,float3 N,float material,Volume vol){
    float3 n=turbulence(vol,float3(p.xy*.013f,18.03f));
    float rough=fbm(vol,p*float3(.019f,.017f,.036f),5,.53f);
    float scrape=fbm(vol,float3(p.x*.014f,p.y*.047f,p.z*.08f),4,.59f);
    float flux=dot(normalize(float3(-.875,.13,.541)),N);
    float light=ss(-.273f,.921f,flux+.27f*rough+.21f*scrape);
    float creases=ss(.54f,.91f,flux-.11f*rough+.21f*scrape);
    float face=ss(.101f,.804f,material+.131f*rough+.091f*scrape);
    float snow=saturate(material+.113f*rough+.092f*n.y);
    float3 base=float3(.227,.274,.312)+.026f*rough+.019f*n.z+.023f*scrape;
    float3 rocks=base+.084f*light+.071f*creases+.113f*min(0.f,material);
    float3 pale=float3(.511,.544,.561)+.131f*light+.041f*rough+.042f*n.x;
    float3 col=mix(rocks,pale,.396f*face+.496f*snow);
    col+=.052f*g((p.x-1632.f)/562.f)*g((p.y+581.f)/717.f);
    float valley=ss(-.153f,-.244f,material)*ss(-461.f,-736.f,p.y);
    col-=.036f*valley;
    col+=.066f*ss(.541f,.846f,material)*ss(1151.f,1467.f,p.x);
    col-=float3(.055f,.044f,.036f)*ss(856.f,483.f,p.x);
    col-=.062f*ss(471.f,181.f,p.x)*ss(-1346.f,-968.f,p.y)*ss(-1793.f,-1124.f,p.x);
    col+=float3(.139,.131,.116)*ss(-1634.f,-2117.f,p.x)*ss(478.f,-616.f,p.y);
    col+=.059f*ss(-1481.f,-2331.f,p.x)*ss(-1087.f,481.f,p.y);
    return col;
}
inline float3 plateauSnow(Image field,Volume vol,float3 p,float3 N,float visibility){
    float2 u=p.xy;
    float control=field.sample(linearClamp,u/10240.f+.5f).g;
    float3 w=p*float3(.025f,.019f,.024f);
    float wind=fbm(vol,w,5,.561f);
    float fine=fbm(vol,w*5.3f,5,.573f);
    float3 grains=turbulence(vol,w*13.f);
    float deposit=control+.227f*fine+.124f*wind+.153f*grains.x;
    float clean=ss(-.067f,.052f,deposit);
    float2 x=float2(14,0),y=x.yx;
    float3 B=normalize(float3(heightAt(field,u-x,true)-heightAt(field,u+x,true),
                              heightAt(field,u-y,true)-heightAt(field,u+y,true),28.f));
    float3 L=normalize(float3(-.911f,.171f,.736f));
    float flux=dot(L,normalize(.63f*B+.37f*N));
    float scattered=ss(-.317f,.466f,flux);
    float pale=.043f*wind+.037f*fine+.027f*grains.y;
    float3 glacier=float3(.637,.647,.651)+pale*.674f+.152f*(flux-.601f);
    float3 blue=float3(.251,.301,.331)+.069f*wind+.047f*fine+.03f*grains.y;
    float3 rock=float3(.219,.267,.29)+.069f*wind+.041f*fine+.04f*grains.z+.105f*(flux-.518f);
    float3 snow=mix(blue,glacier,scattered*(.89f+.11f*visibility));
    float3 result;
    if(p.x>0.f){
        float edge=ss(1386.f,1636.f,p.x+95.f*wind+.141f*p.y);
        edge=max(edge,ss(780.f,411.f,p.x)*ss(494.f,799.f,p.y));
        float east=ss(-823.f,-368.f,p.y)*ss(1038.f,521.f,p.y);
        float hollow=edge*(.67f+.33f*ss(.636f,-.132f,flux))+.47f*(1.f-east);
        result=mix(snow,rock,clean);
        result=mix(result,blue,saturate(hollow));
    } else {
        float lip=ss(-1191.f,-966.f,p.x)*ss(1361.f,1049.f,length(u));
        float light=ss(-.016f,.779f,flux);
        float3 dusk=float3(.178,.229,.255)+.032f*wind+.019f*fine+.011f*grains.x;
        float3 shadow=mix(dusk,blue,.31f*light+.31f*N.z);
        float faceted=ss(.16f,.871f,flux)*ss(.043f,.741f,(.52f-N.x)+.62f*wind+.41f*fine);
        float shine=ss(-1781.f,-1614.f,p.x-.137f*p.y)*ss(-1136.f,-1296.f,p.x)+.81f*ss(52.f,636.f,p.y);
        shadow+=.078f+.041f*faceted+.052f*saturate(shine)*ss(.68f,.91f,flux);
        float eastFace=ss(.11f,-.473f,control)*ss(.561f,.16f,flux);
        float facet=ss(.28f,.623f,flux+.26f*wind-.14f*fine);
        shadow+=.061f*facet-.018f*eastFace+.051f*ss(288.f,649.f,p.y);
        shadow-=float3(.034f,.036f,.042f)*ss(1186.f,988.f,length(u));
        shadow+=.042f*ss(.617f,.91f,flux)*visibility;
        shadow-=.052f*lip;
        float back=ss(-1596.f,-1864.f,p.x+91.f*wind)*ss(366.f,-466.f,p.y);
        shadow+=back*(.338f+.046f*light);
        float cornice=ss(-1357.f,-1526.f,p.x);
        clean*=.393f+.578f*cornice+.241f*g((p.x+1467.f)/128.f)*g((p.y+391.f)/91.f);
        result=mix(shadow,mix(glacier+.078f,rock,.056f+.246f*ss(.336f,-.23f,flux)),clean);
    }
    if(p.x<0.f){
        float coast=ss(-1607.f,-1911.f,p.x-.13f*p.y+59.f*wind);
        result+=coast*(.137f*ss(67.f,-529.f,p.y)-.172f*ss(-41.f,114.f,p.y));
        result-=float3(.087f,.063f,.057f)*ss(-321.f,-568.f,p.y)*g((p.x+1274.f)/217.f);
        result+=.075f*g((p.x+1493.f)/143.f)*g((p.y+629.f)/247.f);
    }
    return result;
}
