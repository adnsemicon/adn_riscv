# seed=1 ops=20
.option norelax
    .section .text
    .globl _start
_start:
    la   x31, buf + 2048
    li   x6, 0x91b7584a2265b1f5
    li   x7, 0xcd613e30d8f16adf
    li   x8, 0x1027c4d1c386bbc4
    li   x9, 0x1e2feb89414c343c
    li   x12, 0xc2ce6f447ed4d57b
    li   x13, 0x78e510617311d8a3
    li   x14, 0x612e7696a6cecc1b
    li   x15, 0x35bf992dc9e9c616
    li   x16, 0x7ce42c8218072e8c
    li   x17, 0xe4b06ce60741c7a8
    li   x18, 0x63ca828dd5f4b3b2
    li   x19, 0x9b810e766ec9d286
    li   x20, 0xc4647159c324c985
    li   x21, 0xb2221a58008a05a6
    li   x22, 0x442e3d437204e52d
    li   x23, 0xcd447e35b8b6d8fe
    li   x24, 0x9755d4c13a902931
    li   x25, 0x1a2b8f1ff1fd42a2
    li   x26, 0x51431193e6c3f339
    li   x27, 0x05b6e6e307d4bedc
    li   x28, 0xa648a7dd06839eb9
    li   x29, 0x025b413f8a9a021e
    ld   x20, -280(x31)
    addi x20, x20, 1
    sd   x20, 1408(x31)
    ld   x6, 1408(x31)
    ld   x23, 1536(x31)
    sw   x29, -1104(x31)
    sw   x15, -1100(x31)
    sw   x22, -1096(x31)
    sw   x17, -1092(x31)
    sw   x6, -1088(x31)
    sw   x21, -1084(x31)
    sw   x25, -1080(x31)
    sw   x28, -1076(x31)
    sw   x9, -1072(x31)
    sw   x13, -1068(x31)
    sw   x28, -1064(x31)
    sw   x17, -1060(x31)
    sw   x9, -1056(x31)
    sw   x18, -1052(x31)
    sw   x24, -1048(x31)
    sw   x21, -1044(x31)
    lwu  x17, -496(x31)
    sd   x26, 1168(x31)
    ld   x23, -64(x31)
    addi x23, x23, 1
    sd   x23, 1256(x31)
    ld   x21, 1256(x31)
    sd   x25, 952(x31)
    ld   x8, 952(x31)
    lhu  x13, 952(x31)
    lw   x19, 956(x31)
    lhu  x23, 952(x31)
    sb   x27, 956(x31)
    lwu  x28, 956(x31)
    ld   x13, 952(x31)
    sh   x14, -1948(x31)
    ld   x20, -152(x31)
    ld   x22, 840(x31)
    ld   x29, -2008(x31)
    addi x29, x29, 1
    sd   x29, 1088(x31)
    ld   x24, 1088(x31)
    sd   x21, -368(x31)
    sb   x19, -361(x31)
    lwu  x24, -368(x31)
    lh   x19, -362(x31)
    lh   x6, -364(x31)
    lw   x22, -364(x31)
    lwu  x15, -368(x31)
    ld   x28, -368(x31)
    sh   x25, -1298(x31)
    sd   x7, 40(x31)
    ld   x8, 40(x31)
    sb   x6, 47(x31)
    lb   x16, 43(x31)
    sh   x19, 42(x31)
    lb   x13, 41(x31)
    sw   x24, 44(x31)
    ld   x13, 40(x31)
    sd   x22, 360(x31)
    lbu  x23, 367(x31)
    sh   x17, 360(x31)
    lh   x21, 364(x31)
    sd   x9, 360(x31)
    lb   x27, 363(x31)
    lh   x15, 360(x31)
    ld   x6, 360(x31)
    lb   x22, -736(x31)
    sd   x25, 1440(x31)
    sd   x15, 1440(x31)
    lw   x20, 1440(x31)
    ld   x29, 1440(x31)
    ld   x7, 1440(x31)
    lb   x14, 1442(x31)
    sb   x8, 1444(x31)
    ld   x8, 1440(x31)
    lh   x21, -752(x31)
    sh   x25, -2016(x31)
    sh   x7, -2014(x31)
    sh   x26, -2012(x31)
    sh   x14, -2010(x31)
    sh   x26, -2008(x31)
    sh   x22, -2006(x31)
    sh   x13, -2004(x31)
    sh   x27, -2002(x31)
    sh   x24, -2000(x31)
    sh   x7, -1998(x31)
    sh   x20, -1996(x31)
    sh   x14, -1994(x31)
    sh   x19, -1992(x31)
    sh   x9, -1990(x31)
    sh   x14, -1988(x31)
    sh   x26, -1986(x31)
    sd   x26, 1496(x31)
    sd   x9, 1496(x31)
    ld   x17, 1496(x31)
    lw   x6, 1500(x31)
    lbu  x17, 1502(x31)
    sb   x14, 1498(x31)
    lbu  x18, 1498(x31)
    ld   x21, 1496(x31)
    # read back the whole buffer
    ld   x6, -2048(x31)
    ld   x6, -2040(x31)
    ld   x6, -2032(x31)
    ld   x6, -2024(x31)
    ld   x6, -2016(x31)
    ld   x6, -2008(x31)
    ld   x6, -2000(x31)
    ld   x6, -1992(x31)
    ld   x6, -1984(x31)
    ld   x6, -1976(x31)
    ld   x6, -1968(x31)
    ld   x6, -1960(x31)
    ld   x6, -1952(x31)
    ld   x6, -1944(x31)
    ld   x6, -1936(x31)
    ld   x6, -1928(x31)
    ld   x6, -1920(x31)
    ld   x6, -1912(x31)
    ld   x6, -1904(x31)
    ld   x6, -1896(x31)
    ld   x6, -1888(x31)
    ld   x6, -1880(x31)
    ld   x6, -1872(x31)
    ld   x6, -1864(x31)
    ld   x6, -1856(x31)
    ld   x6, -1848(x31)
    ld   x6, -1840(x31)
    ld   x6, -1832(x31)
    ld   x6, -1824(x31)
    ld   x6, -1816(x31)
    ld   x6, -1808(x31)
    ld   x6, -1800(x31)
    ld   x6, -1792(x31)
    ld   x6, -1784(x31)
    ld   x6, -1776(x31)
    ld   x6, -1768(x31)
    ld   x6, -1760(x31)
    ld   x6, -1752(x31)
    ld   x6, -1744(x31)
    ld   x6, -1736(x31)
    ld   x6, -1728(x31)
    ld   x6, -1720(x31)
    ld   x6, -1712(x31)
    ld   x6, -1704(x31)
    ld   x6, -1696(x31)
    ld   x6, -1688(x31)
    ld   x6, -1680(x31)
    ld   x6, -1672(x31)
    ld   x6, -1664(x31)
    ld   x6, -1656(x31)
    ld   x6, -1648(x31)
    ld   x6, -1640(x31)
    ld   x6, -1632(x31)
    ld   x6, -1624(x31)
    ld   x6, -1616(x31)
    ld   x6, -1608(x31)
    ld   x6, -1600(x31)
    ld   x6, -1592(x31)
    ld   x6, -1584(x31)
    ld   x6, -1576(x31)
    ld   x6, -1568(x31)
    ld   x6, -1560(x31)
    ld   x6, -1552(x31)
    ld   x6, -1544(x31)
    ld   x6, -1536(x31)
    ld   x6, -1528(x31)
    ld   x6, -1520(x31)
    ld   x6, -1512(x31)
    ld   x6, -1504(x31)
    ld   x6, -1496(x31)
    ld   x6, -1488(x31)
    ld   x6, -1480(x31)
    ld   x6, -1472(x31)
    ld   x6, -1464(x31)
    ld   x6, -1456(x31)
    ld   x6, -1448(x31)
    ld   x6, -1440(x31)
    ld   x6, -1432(x31)
    ld   x6, -1424(x31)
    ld   x6, -1416(x31)
    ld   x6, -1408(x31)
    ld   x6, -1400(x31)
    ld   x6, -1392(x31)
    ld   x6, -1384(x31)
    ld   x6, -1376(x31)
    ld   x6, -1368(x31)
    ld   x6, -1360(x31)
    ld   x6, -1352(x31)
    ld   x6, -1344(x31)
    ld   x6, -1336(x31)
    ld   x6, -1328(x31)
    ld   x6, -1320(x31)
    ld   x6, -1312(x31)
    ld   x6, -1304(x31)
    ld   x6, -1296(x31)
    ld   x6, -1288(x31)
    ld   x6, -1280(x31)
    ld   x6, -1272(x31)
    ld   x6, -1264(x31)
    ld   x6, -1256(x31)
    ld   x6, -1248(x31)
    ld   x6, -1240(x31)
    ld   x6, -1232(x31)
    ld   x6, -1224(x31)
    ld   x6, -1216(x31)
    ld   x6, -1208(x31)
    ld   x6, -1200(x31)
    ld   x6, -1192(x31)
    ld   x6, -1184(x31)
    ld   x6, -1176(x31)
    ld   x6, -1168(x31)
    ld   x6, -1160(x31)
    ld   x6, -1152(x31)
    ld   x6, -1144(x31)
    ld   x6, -1136(x31)
    ld   x6, -1128(x31)
    ld   x6, -1120(x31)
    ld   x6, -1112(x31)
    ld   x6, -1104(x31)
    ld   x6, -1096(x31)
    ld   x6, -1088(x31)
    ld   x6, -1080(x31)
    ld   x6, -1072(x31)
    ld   x6, -1064(x31)
    ld   x6, -1056(x31)
    ld   x6, -1048(x31)
    ld   x6, -1040(x31)
    ld   x6, -1032(x31)
    ld   x6, -1024(x31)
    ld   x6, -1016(x31)
    ld   x6, -1008(x31)
    ld   x6, -1000(x31)
    ld   x6, -992(x31)
    ld   x6, -984(x31)
    ld   x6, -976(x31)
    ld   x6, -968(x31)
    ld   x6, -960(x31)
    ld   x6, -952(x31)
    ld   x6, -944(x31)
    ld   x6, -936(x31)
    ld   x6, -928(x31)
    ld   x6, -920(x31)
    ld   x6, -912(x31)
    ld   x6, -904(x31)
    ld   x6, -896(x31)
    ld   x6, -888(x31)
    ld   x6, -880(x31)
    ld   x6, -872(x31)
    ld   x6, -864(x31)
    ld   x6, -856(x31)
    ld   x6, -848(x31)
    ld   x6, -840(x31)
    ld   x6, -832(x31)
    ld   x6, -824(x31)
    ld   x6, -816(x31)
    ld   x6, -808(x31)
    ld   x6, -800(x31)
    ld   x6, -792(x31)
    ld   x6, -784(x31)
    ld   x6, -776(x31)
    ld   x6, -768(x31)
    ld   x6, -760(x31)
    ld   x6, -752(x31)
    ld   x6, -744(x31)
    ld   x6, -736(x31)
    ld   x6, -728(x31)
    ld   x6, -720(x31)
    ld   x6, -712(x31)
    ld   x6, -704(x31)
    ld   x6, -696(x31)
    ld   x6, -688(x31)
    ld   x6, -680(x31)
    ld   x6, -672(x31)
    ld   x6, -664(x31)
    ld   x6, -656(x31)
    ld   x6, -648(x31)
    ld   x6, -640(x31)
    ld   x6, -632(x31)
    ld   x6, -624(x31)
    ld   x6, -616(x31)
    ld   x6, -608(x31)
    ld   x6, -600(x31)
    ld   x6, -592(x31)
    ld   x6, -584(x31)
    ld   x6, -576(x31)
    ld   x6, -568(x31)
    ld   x6, -560(x31)
    ld   x6, -552(x31)
    ld   x6, -544(x31)
    ld   x6, -536(x31)
    ld   x6, -528(x31)
    ld   x6, -520(x31)
    ld   x6, -512(x31)
    ld   x6, -504(x31)
    ld   x6, -496(x31)
    ld   x6, -488(x31)
    ld   x6, -480(x31)
    ld   x6, -472(x31)
    ld   x6, -464(x31)
    ld   x6, -456(x31)
    ld   x6, -448(x31)
    ld   x6, -440(x31)
    ld   x6, -432(x31)
    ld   x6, -424(x31)
    ld   x6, -416(x31)
    ld   x6, -408(x31)
    ld   x6, -400(x31)
    ld   x6, -392(x31)
    ld   x6, -384(x31)
    ld   x6, -376(x31)
    ld   x6, -368(x31)
    ld   x6, -360(x31)
    ld   x6, -352(x31)
    ld   x6, -344(x31)
    ld   x6, -336(x31)
    ld   x6, -328(x31)
    ld   x6, -320(x31)
    ld   x6, -312(x31)
    ld   x6, -304(x31)
    ld   x6, -296(x31)
    ld   x6, -288(x31)
    ld   x6, -280(x31)
    ld   x6, -272(x31)
    ld   x6, -264(x31)
    ld   x6, -256(x31)
    ld   x6, -248(x31)
    ld   x6, -240(x31)
    ld   x6, -232(x31)
    ld   x6, -224(x31)
    ld   x6, -216(x31)
    ld   x6, -208(x31)
    ld   x6, -200(x31)
    ld   x6, -192(x31)
    ld   x6, -184(x31)
    ld   x6, -176(x31)
    ld   x6, -168(x31)
    ld   x6, -160(x31)
    ld   x6, -152(x31)
    ld   x6, -144(x31)
    ld   x6, -136(x31)
    ld   x6, -128(x31)
    ld   x6, -120(x31)
    ld   x6, -112(x31)
    ld   x6, -104(x31)
    ld   x6, -96(x31)
    ld   x6, -88(x31)
    ld   x6, -80(x31)
    ld   x6, -72(x31)
    ld   x6, -64(x31)
    ld   x6, -56(x31)
    ld   x6, -48(x31)
    ld   x6, -40(x31)
    ld   x6, -32(x31)
    ld   x6, -24(x31)
    ld   x6, -16(x31)
    ld   x6, -8(x31)
    ld   x6, 0(x31)
    ld   x6, 8(x31)
    ld   x6, 16(x31)
    ld   x6, 24(x31)
    ld   x6, 32(x31)
    ld   x6, 40(x31)
    ld   x6, 48(x31)
    ld   x6, 56(x31)
    ld   x6, 64(x31)
    ld   x6, 72(x31)
    ld   x6, 80(x31)
    ld   x6, 88(x31)
    ld   x6, 96(x31)
    ld   x6, 104(x31)
    ld   x6, 112(x31)
    ld   x6, 120(x31)
    ld   x6, 128(x31)
    ld   x6, 136(x31)
    ld   x6, 144(x31)
    ld   x6, 152(x31)
    ld   x6, 160(x31)
    ld   x6, 168(x31)
    ld   x6, 176(x31)
    ld   x6, 184(x31)
    ld   x6, 192(x31)
    ld   x6, 200(x31)
    ld   x6, 208(x31)
    ld   x6, 216(x31)
    ld   x6, 224(x31)
    ld   x6, 232(x31)
    ld   x6, 240(x31)
    ld   x6, 248(x31)
    ld   x6, 256(x31)
    ld   x6, 264(x31)
    ld   x6, 272(x31)
    ld   x6, 280(x31)
    ld   x6, 288(x31)
    ld   x6, 296(x31)
    ld   x6, 304(x31)
    ld   x6, 312(x31)
    ld   x6, 320(x31)
    ld   x6, 328(x31)
    ld   x6, 336(x31)
    ld   x6, 344(x31)
    ld   x6, 352(x31)
    ld   x6, 360(x31)
    ld   x6, 368(x31)
    ld   x6, 376(x31)
    ld   x6, 384(x31)
    ld   x6, 392(x31)
    ld   x6, 400(x31)
    ld   x6, 408(x31)
    ld   x6, 416(x31)
    ld   x6, 424(x31)
    ld   x6, 432(x31)
    ld   x6, 440(x31)
    ld   x6, 448(x31)
    ld   x6, 456(x31)
    ld   x6, 464(x31)
    ld   x6, 472(x31)
    ld   x6, 480(x31)
    ld   x6, 488(x31)
    ld   x6, 496(x31)
    ld   x6, 504(x31)
    ld   x6, 512(x31)
    ld   x6, 520(x31)
    ld   x6, 528(x31)
    ld   x6, 536(x31)
    ld   x6, 544(x31)
    ld   x6, 552(x31)
    ld   x6, 560(x31)
    ld   x6, 568(x31)
    ld   x6, 576(x31)
    ld   x6, 584(x31)
    ld   x6, 592(x31)
    ld   x6, 600(x31)
    ld   x6, 608(x31)
    ld   x6, 616(x31)
    ld   x6, 624(x31)
    ld   x6, 632(x31)
    ld   x6, 640(x31)
    ld   x6, 648(x31)
    ld   x6, 656(x31)
    ld   x6, 664(x31)
    ld   x6, 672(x31)
    ld   x6, 680(x31)
    ld   x6, 688(x31)
    ld   x6, 696(x31)
    ld   x6, 704(x31)
    ld   x6, 712(x31)
    ld   x6, 720(x31)
    ld   x6, 728(x31)
    ld   x6, 736(x31)
    ld   x6, 744(x31)
    ld   x6, 752(x31)
    ld   x6, 760(x31)
    ld   x6, 768(x31)
    ld   x6, 776(x31)
    ld   x6, 784(x31)
    ld   x6, 792(x31)
    ld   x6, 800(x31)
    ld   x6, 808(x31)
    ld   x6, 816(x31)
    ld   x6, 824(x31)
    ld   x6, 832(x31)
    ld   x6, 840(x31)
    ld   x6, 848(x31)
    ld   x6, 856(x31)
    ld   x6, 864(x31)
    ld   x6, 872(x31)
    ld   x6, 880(x31)
    ld   x6, 888(x31)
    ld   x6, 896(x31)
    ld   x6, 904(x31)
    ld   x6, 912(x31)
    ld   x6, 920(x31)
    ld   x6, 928(x31)
    ld   x6, 936(x31)
    ld   x6, 944(x31)
    ld   x6, 952(x31)
    ld   x6, 960(x31)
    ld   x6, 968(x31)
    ld   x6, 976(x31)
    ld   x6, 984(x31)
    ld   x6, 992(x31)
    ld   x6, 1000(x31)
    ld   x6, 1008(x31)
    ld   x6, 1016(x31)
    ld   x6, 1024(x31)
    ld   x6, 1032(x31)
    ld   x6, 1040(x31)
    ld   x6, 1048(x31)
    ld   x6, 1056(x31)
    ld   x6, 1064(x31)
    ld   x6, 1072(x31)
    ld   x6, 1080(x31)
    ld   x6, 1088(x31)
    ld   x6, 1096(x31)
    ld   x6, 1104(x31)
    ld   x6, 1112(x31)
    ld   x6, 1120(x31)
    ld   x6, 1128(x31)
    ld   x6, 1136(x31)
    ld   x6, 1144(x31)
    ld   x6, 1152(x31)
    ld   x6, 1160(x31)
    ld   x6, 1168(x31)
    ld   x6, 1176(x31)
    ld   x6, 1184(x31)
    ld   x6, 1192(x31)
    ld   x6, 1200(x31)
    ld   x6, 1208(x31)
    ld   x6, 1216(x31)
    ld   x6, 1224(x31)
    ld   x6, 1232(x31)
    ld   x6, 1240(x31)
    ld   x6, 1248(x31)
    ld   x6, 1256(x31)
    ld   x6, 1264(x31)
    ld   x6, 1272(x31)
    ld   x6, 1280(x31)
    ld   x6, 1288(x31)
    ld   x6, 1296(x31)
    ld   x6, 1304(x31)
    ld   x6, 1312(x31)
    ld   x6, 1320(x31)
    ld   x6, 1328(x31)
    ld   x6, 1336(x31)
    ld   x6, 1344(x31)
    ld   x6, 1352(x31)
    ld   x6, 1360(x31)
    ld   x6, 1368(x31)
    ld   x6, 1376(x31)
    ld   x6, 1384(x31)
    ld   x6, 1392(x31)
    ld   x6, 1400(x31)
    ld   x6, 1408(x31)
    ld   x6, 1416(x31)
    ld   x6, 1424(x31)
    ld   x6, 1432(x31)
    ld   x6, 1440(x31)
    ld   x6, 1448(x31)
    ld   x6, 1456(x31)
    ld   x6, 1464(x31)
    ld   x6, 1472(x31)
    ld   x6, 1480(x31)
    ld   x6, 1488(x31)
    ld   x6, 1496(x31)
    ld   x6, 1504(x31)
    ld   x6, 1512(x31)
    ld   x6, 1520(x31)
    ld   x6, 1528(x31)
    ld   x6, 1536(x31)
    ld   x6, 1544(x31)
    ld   x6, 1552(x31)
    ld   x6, 1560(x31)
    ld   x6, 1568(x31)
    ld   x6, 1576(x31)
    ld   x6, 1584(x31)
    ld   x6, 1592(x31)
    ld   x6, 1600(x31)
    ld   x6, 1608(x31)
    ld   x6, 1616(x31)
    ld   x6, 1624(x31)
    ld   x6, 1632(x31)
    ld   x6, 1640(x31)
    ld   x6, 1648(x31)
    ld   x6, 1656(x31)
    ld   x6, 1664(x31)
    ld   x6, 1672(x31)
    ld   x6, 1680(x31)
    ld   x6, 1688(x31)
    ld   x6, 1696(x31)
    ld   x6, 1704(x31)
    ld   x6, 1712(x31)
    ld   x6, 1720(x31)
    ld   x6, 1728(x31)
    ld   x6, 1736(x31)
    ld   x6, 1744(x31)
    ld   x6, 1752(x31)
    ld   x6, 1760(x31)
    ld   x6, 1768(x31)
    ld   x6, 1776(x31)
    ld   x6, 1784(x31)
    ld   x6, 1792(x31)
    ld   x6, 1800(x31)
    ld   x6, 1808(x31)
    ld   x6, 1816(x31)
    ld   x6, 1824(x31)
    ld   x6, 1832(x31)
    ld   x6, 1840(x31)
    ld   x6, 1848(x31)
    ld   x6, 1856(x31)
    ld   x6, 1864(x31)
    ld   x6, 1872(x31)
    ld   x6, 1880(x31)
    ld   x6, 1888(x31)
    ld   x6, 1896(x31)
    ld   x6, 1904(x31)
    ld   x6, 1912(x31)
    ld   x6, 1920(x31)
    ld   x6, 1928(x31)
    ld   x6, 1936(x31)
    ld   x6, 1944(x31)
    ld   x6, 1952(x31)
    ld   x6, 1960(x31)
    ld   x6, 1968(x31)
    ld   x6, 1976(x31)
    ld   x6, 1984(x31)
    ld   x6, 1992(x31)
    ld   x6, 2000(x31)
    ld   x6, 2008(x31)
    ld   x6, 2016(x31)
    ld   x6, 2024(x31)
    ld   x6, 2032(x31)
    ld   x6, 2040(x31)
    .rept 128
    .word 0
    .endr

    .section .data
    .align 4
buf:
    .dword 0x443baac536891eeb
    .dword 0x18ae013eaca91679
    .dword 0x611575c2d67393d6
    .dword 0x8c31406deea3d685
    .dword 0xea190b2a58068a9d
    .dword 0xd6730839e1e48557
    .dword 0x88c9da8aafe673f6
    .dword 0xc49872c67c081bb7
    .dword 0x88534206fc4a447e
    .dword 0x10b8fe223c116549
    .dword 0x0a57af35b9b81635
    .dword 0x220d672b15ad9a9d
    .dword 0x2aa3300b2b711343
    .dword 0x89c80c4de9367ed9
    .dword 0x449c4ca23685156b
    .dword 0x550d40ddc2557035
    .dword 0x8181e84d99a74924
    .dword 0x415ac400d7547080
    .dword 0x56befa395e3c536c
    .dword 0x1d296588571ceeee
    .dword 0x3c35612e4a8d15d8
    .dword 0xf1a9a658de0f39a7
    .dword 0xc78fec459a9e994c
    .dword 0xb7115c02f44d7e40
    .dword 0x7d2186d3e323ce54
    .dword 0x947810d822a608bf
    .dword 0xc52f4fbe8d19821f
    .dword 0x521b18a91ab1c42f
    .dword 0x6816de060a04ef48
    .dword 0x6156c4df12bccdcb
    .dword 0xfdc1786bddbd358f
    .dword 0x25b7501ac9c1ffef
    .dword 0x20012170d418f7af
    .dword 0x1d5c482557450e65
    .dword 0x96605d959d7cd4f6
    .dword 0xed192da3c82ad589
    .dword 0x139f711060c73494
    .dword 0x8cdece75921ebce6
    .dword 0x90e32e8239455353
    .dword 0xf3c668b114ed2049
    .dword 0x5d698c8b44480030
    .dword 0x4ba955f3e4096150
    .dword 0x88c780f6907f9669
    .dword 0x1d43d1ffecd1345e
    .dword 0xe592067375305db7
    .dword 0x1b943cfc46f57327
    .dword 0x0bb662a8c979cb06
    .dword 0x4bb57b5cd3e89d32
    .dword 0x9d19ee45032b7328
    .dword 0x03b96d91aba018ea
    .dword 0x69dd649317788b95
    .dword 0xd37c99611d775b7c
    .dword 0xca357568e2934bf1
    .dword 0x301ba9880a3efb80
    .dword 0xc91752a33d589cab
    .dword 0x96380ed6fcf7f49d
    .dword 0x297a21d76bc78bf5
    .dword 0x736ebf511d95389b
    .dword 0xae4ecf4b2ad9a40a
    .dword 0x28b09a933dcdb856
    .dword 0xd85328b6be773448
    .dword 0x6f62e63a1a5356b5
    .dword 0xf6f62c28e927db48
    .dword 0xce75f4ba60d6c766
    .dword 0x8afd2973f8633958
    .dword 0xd17f6494e8c2d219
    .dword 0x8cda80a34b452123
    .dword 0xb62c228e40df7c9a
    .dword 0x50806f017a1d556c
    .dword 0x35263b4519a2105c
    .dword 0x51423286a6ecc31f
    .dword 0x06faadb10a248cff
    .dword 0xc96fa75802b087f8
    .dword 0xecf45ccbfb8a99a2
    .dword 0xb9fad67e4ba927c3
    .dword 0x51fbfcc798b8da9f
    .dword 0x642a357c732902f4
    .dword 0x6607b61550332cb8
    .dword 0x106ee2ab101e75eb
    .dword 0x513dd1a6e9d40f2b
    .dword 0x99f86c8df845aed9
    .dword 0x74b31bfbf8449560
    .dword 0x40041e001c823d9e
    .dword 0xc8fea5d73716e7ea
    .dword 0xc725bd979e289761
    .dword 0xe4264c9ffade312d
    .dword 0xde1bf0cd8afc5bee
    .dword 0x780b25d9b02d3504
    .dword 0x5b177a38a96dfb2c
    .dword 0x2ee7af97425375be
    .dword 0x3534ccae8aa67235
    .dword 0x32ffd03d4eac98d6
    .dword 0x5c47577b3f12d68e
    .dword 0xd1ea041814d4954e
    .dword 0x16e3e38047e1a38b
    .dword 0xc0d76560fbbe9381
    .dword 0x172a401272a9b8a4
    .dword 0x93090287a6ea2981
    .dword 0x56c11669a4ba3161
    .dword 0x3a389b09f0d3fa5c
    .dword 0xf772f8ea63f666e0
    .dword 0x0a8266954e896a65
    .dword 0x2fd2f79253c617eb
    .dword 0xcaf078b051158de5
    .dword 0x9439c746d8ddd2ef
    .dword 0xebddb098e4bc6e82
    .dword 0x3eefe7344d84e990
    .dword 0x19d7b4035596dfde
    .dword 0x9c842b6a8b525b4f
    .dword 0xcebcc1ba943863a5
    .dword 0x179030da98910052
    .dword 0x385c1b333ebebe3e
    .dword 0xceea590b05373b76
    .dword 0x66daa3653e67026c
    .dword 0x449fd49b12840ea1
    .dword 0xde1827478d1bc13a
    .dword 0xbaaad6511227932f
    .dword 0x0581f255133bb4c2
    .dword 0x0289eb06a2a866b4
    .dword 0xc02fc22a4a7347fa
    .dword 0x5bf3f74dcacc9ec8
    .dword 0x780587f07e465b19
    .dword 0xdbeef77adcd69029
    .dword 0x19d6d73b2778507c
    .dword 0xc71a5b11805db06a
    .dword 0x53fdf07ccb8409d6
    .dword 0x825f854213bd488e
    .dword 0xaa4da822f3009a5c
    .dword 0x2df810b92c599859
    .dword 0x2649c1b0c6b5a1c6
    .dword 0x243bd888fc2222d2
    .dword 0xdd946658d2511c38
    .dword 0x4e3d4d0f51dd5d5c
    .dword 0xb59641d21b5c56d3
    .dword 0xd5ae305b83acfb7e
    .dword 0x9a15a311eb5af9f9
    .dword 0x20552f5f4b2220a4
    .dword 0x34ecf2ede4cd6075
    .dword 0x8ba56d3424452ecf
    .dword 0xb8fe2f4be91553a9
    .dword 0xc79d444008216b65
    .dword 0xd22f02f350e9e079
    .dword 0x9f9f80d0e730cb28
    .dword 0xac153076cdc98666
    .dword 0x8d8e3b13e83b3ab1
    .dword 0xf1878d5fd739543b
    .dword 0xfca7cb5fbf05f8fa
    .dword 0x3497553cb0894f5a
    .dword 0x4c8670622d9b8ebf
    .dword 0x899918a76ec15d38
    .dword 0x0c6e5973286bef29
    .dword 0xdcb284f8b6febc3a
    .dword 0x3f4ed95aaaf38c2f
    .dword 0xc71c5cf140a980bd
    .dword 0xae9c8563107d72d5
    .dword 0x725a9a5bf6a07500
    .dword 0x6e1fb6adcee9a4fd
    .dword 0x400e67ed8c9cf440
    .dword 0x707c70b48a97b9d8
    .dword 0x89be4b4bd9ee50e2
    .dword 0x02c8261b740c1a65
    .dword 0xd6172adf654d479a
    .dword 0x2be893f456b30574
    .dword 0x7c5c483d420a4323
    .dword 0xcb06718c063fa2b6
    .dword 0xeec1754ca57d041e
    .dword 0xf9ef954e6aabcb78
    .dword 0x04d759889213147b
    .dword 0xb11379a20ff44f65
    .dword 0x947f81435add92d1
    .dword 0x97f2a70223669676
    .dword 0x237475e120087497
    .dword 0xfbb41d1442553a33
    .dword 0x46e3db95d4350b28
    .dword 0x906704c365d60b6e
    .dword 0x2c139c1966ad51fd
    .dword 0x16d8e80e9cc930d3
    .dword 0x7c6a47a73bc8996b
    .dword 0x2d75c25d01ea0639
    .dword 0x5136bf628758ff4d
    .dword 0xe49df6bb803af506
    .dword 0xeba1a9d3a61a59e3
    .dword 0xee1b8cc470358a27
    .dword 0xa39cc4b2afbf5310
    .dword 0x39c97ab1bb3e780f
    .dword 0x501fc6f43d061f79
    .dword 0xafdbe9d27ebd0e05
    .dword 0xf4dfc9a57a946602
    .dword 0xb67d153d399dab3c
    .dword 0x564274036988f668
    .dword 0x9c7d498a8f76dc87
    .dword 0xba6cac4ae82d2fef
    .dword 0xa745ba6deaeed19b
    .dword 0xf8ec2d3446752b5c
    .dword 0x382f21e4a57b7700
    .dword 0xebee35210c56a92d
    .dword 0xc360b3b71251310b
    .dword 0xa5319f4782fe3a4a
    .dword 0x5e6279dbe09edd5a
    .dword 0x82fa4d7a28d2e08e
    .dword 0xcadff918c41a66d9
    .dword 0x342f22bae20cea4a
    .dword 0x4c78c7ab4fd24206
    .dword 0x4cb05ec1b14b69dc
    .dword 0x8d64b3add9577b6b
    .dword 0x2a4926f05f221dfc
    .dword 0xb386d25cb38742ad
    .dword 0x76fbb6edbc85e5de
    .dword 0x15c0cdd59836404c
    .dword 0x1f8ce97adb34fa8d
    .dword 0x9b29b54be587dd21
    .dword 0x83924f05f5c7b9aa
    .dword 0x60900772923c4e5d
    .dword 0x27e125a42d206ada
    .dword 0x6d3fad4c40270546
    .dword 0xf112cfd037b5dbac
    .dword 0xb8378d8291cbe386
    .dword 0xc842c19ac1fbe94c
    .dword 0x7eba03520d589a58
    .dword 0x64c371cfae7fba11
    .dword 0xa310a849b7975b28
    .dword 0x624c4b62591550ff
    .dword 0xd87064fc83dab265
    .dword 0x8b5230ed2a30363b
    .dword 0xfe8b2b79bada7947
    .dword 0x863043d70a6be26c
    .dword 0x1724925ffb314da0
    .dword 0x4153bbc7ced5669f
    .dword 0x19de2deda0e20045
    .dword 0xbca5f87b447c999d
    .dword 0x156eab79e9b161f4
    .dword 0xf98ddc84f59dc887
    .dword 0xf81f5c80239dc599
    .dword 0x9ded54fdc69806ea
    .dword 0xf78047cfd788c7cc
    .dword 0xafc6ee6fa8e33c94
    .dword 0x14fe7ebcb34dec74
    .dword 0xd9d9320e71ef5e7a
    .dword 0x3db18a28ec9f6fbf
    .dword 0xd9db30aff8a10e70
    .dword 0xf0a3a66861e1e80d
    .dword 0xe746ebebcd7e80a2
    .dword 0x65b184f76ed3f30b
    .dword 0xe8fb46b52a2d551f
    .dword 0x702938155351d2c1
    .dword 0x9f55c5fc20572aeb
    .dword 0x7ceb5fb4e8acabff
    .dword 0x36469fabf59cd100
    .dword 0x6e6716981e830596
    .dword 0x88b7cc6b99c61aa8
    .dword 0xe8c7a01d68815fda
    .dword 0xa9172a051e3b25e5
    .dword 0x47158a7e4ba44898
    .dword 0x60fc47fa3f8b1baa
    .dword 0x8f332483bfe4440e
    .dword 0xf5b5b9340106bb05
    .dword 0x8742ced2309944e2
    .dword 0x943ec25a70536e9b
    .dword 0x07e30f1105628748
    .dword 0xf91c85fda0a59518
    .dword 0x3e0363339b0a6817
    .dword 0x42a95d35d5d8575d
    .dword 0x2c400b9534e41e75
    .dword 0x25fe3a1848e772ba
    .dword 0x335082dc8ad6c1c4
    .dword 0x4fa6961145f21e94
    .dword 0xc1e6415a95f2ee55
    .dword 0xd51536644039d142
    .dword 0x72470addaefba2ae
    .dword 0xdc7a4beeca84ebca
    .dword 0xdae720b2cf03fd21
    .dword 0x2b00b570f93ee7cc
    .dword 0x5b616e428b9dd3d4
    .dword 0x6b82ed5c7da5ad52
    .dword 0x1f2e490cdb0f0126
    .dword 0x357d6f2ec4e199a1
    .dword 0xe1018cc5920f3663
    .dword 0x346f3293621d1733
    .dword 0xcf80f75148b75541
    .dword 0xe76db5ef1baf02cf
    .dword 0x062ebc92cebb898a
    .dword 0x91be34eb1e39ef8e
    .dword 0x03621f97bf4cc645
    .dword 0x4be1b2488b97ef45
    .dword 0xac859f8ff706a832
    .dword 0xb96cc27ac2d532fa
    .dword 0xa63e0c32f93897b0
    .dword 0x133f3b0a22f7d343
    .dword 0x5fac971a80185844
    .dword 0xce33dd7092947d94
    .dword 0x6fea51ca4fae2cf5
    .dword 0xad611a3e80c6bcbd
    .dword 0xc234472f5b58796a
    .dword 0x52dd34d68744d3c0
    .dword 0x1fb7f62800375c0d
    .dword 0xb7ccba58713b831b
    .dword 0x59a78b137315d969
    .dword 0x8a0f42834e0751d7
    .dword 0x56e0a246663f423b
    .dword 0xbb2b92c3c87868fa
    .dword 0x92484194aef4259c
    .dword 0x1cf3d1797e0750ea
    .dword 0xeaf5c033a5cd95e7
    .dword 0x61e406a660a7a7b7
    .dword 0x8e903fd93433b60c
    .dword 0xfead3bed00fdfeae
    .dword 0xa2b249ab47122faa
    .dword 0xb8e7df9b992149e8
    .dword 0xbd1296cde1b4a960
    .dword 0xba7725a3d454f36d
    .dword 0x32e9c06982ce49de
    .dword 0xec5df2c7fcad3888
    .dword 0x99d026a7762a2ba5
    .dword 0x84546026d5a7eb2e
    .dword 0xeffe76e068b1f3c9
    .dword 0xb64e172fbea01ca0
    .dword 0xfcd26dadfcd2cf1e
    .dword 0xb3f0b94c4e2a89f5
    .dword 0x730b19ec2b999f07
    .dword 0xab3920349eba8775
    .dword 0x3286423887ecbe86
    .dword 0x86b46f015c03151c
    .dword 0xadb5555600e6a305
    .dword 0x9450085b63a029a5
    .dword 0xf86668c16d05c818
    .dword 0x5604c3b667be9998
    .dword 0x9f22ce0adc7a9283
    .dword 0xf977edf4959d133d
    .dword 0xb312ad6fbbdc55a2
    .dword 0xf7adc0aee5dd6001
    .dword 0x1157c8b3bfaf9e2f
    .dword 0xfcd58c0f7e21b8aa
    .dword 0x3f64c50cbeeaac97
    .dword 0xf78d9952a3ee54d4
    .dword 0x4a77814ea6142e5b
    .dword 0x055198c0a1326797
    .dword 0xb8a61715683115a8
    .dword 0x27f52fa9a117511f
    .dword 0xc76330afa23c4b27
    .dword 0x65b699ecefe6f675
    .dword 0x452fac9ac850320a
    .dword 0x2d9b4f22d8a50636
    .dword 0x12cb2f3fc47addc9
    .dword 0xc6ad0327d0b93207
    .dword 0x0297c0d69aff956c
    .dword 0xe9a413ca59758f83
    .dword 0xcc5d375a43bbba66
    .dword 0x6940776cb540cce4
    .dword 0xaf5e490bdfbaaafa
    .dword 0x4dbd3dc98b53c16b
    .dword 0x764a44e326ee0eac
    .dword 0x4264d159d53dde5e
    .dword 0x2b6c57637c0b03ee
    .dword 0x82a4c12e779409b9
    .dword 0x45547d9d0b9e8d4d
    .dword 0x193fd24d82a1c54c
    .dword 0x9733ef95bea7c879
    .dword 0x11db6acf6c2f5ecc
    .dword 0x1126d71a5aece68f
    .dword 0x714699bda826e5f1
    .dword 0x2a04ff67050dc58c
    .dword 0xb5d28dee81d57930
    .dword 0x29606598f23562b7
    .dword 0x17d259adb0c12c60
    .dword 0xa2cf179f66e47927
    .dword 0x469a8a20b05c4a59
    .dword 0x4ded5faa9ae0e1b9
    .dword 0x873116f03579c67e
    .dword 0x3cbb5615352c5f80
    .dword 0x557d728ce2d28da8
    .dword 0x118cc43e44e1b856
    .dword 0xb2fe7205132ba600
    .dword 0xe90c0722d4a74958
    .dword 0xa8a6217585f049fe
    .dword 0x77cab1f95e42e3e0
    .dword 0x8ec2361582f2e770
    .dword 0x0cbbeab0bc9a0e0c
    .dword 0x4c0015082b265442
    .dword 0xbc2e9ff5a72f6600
    .dword 0xff11dc91b6a3ce92
    .dword 0x8e65e4cfd0a410da
    .dword 0x5b1916cd450f0864
    .dword 0xbd6679c09c1317a3
    .dword 0x647ec1543b6bd0a4
    .dword 0x6653c3b78fa09fa2
    .dword 0x7bcec85d2c1ffacc
    .dword 0x427005f6ca2e3611
    .dword 0x9c434723dde138d8
    .dword 0xb74f34105463852d
    .dword 0x423e96d038e9de81
    .dword 0x9c25b2dbf6bad673
    .dword 0x3e85b0a9b4e9a806
    .dword 0xa92cd2ded802cb08
    .dword 0xda0dbc7807d11b6b
    .dword 0xde518343e63ea3d6
    .dword 0x6710b0e79f5904a6
    .dword 0xed9140c051080deb
    .dword 0xeee133ea6e883110
    .dword 0x3f98e0eec2f7c23f
    .dword 0x44e32dbdc910c201
    .dword 0x1291f006309d57ed
    .dword 0xbb798e9ba03a1915
    .dword 0xdefd56702a66b259
    .dword 0x9442f362f919cb32
    .dword 0x94d8cd47718e3baf
    .dword 0xeed4b1f0e9c3deee
    .dword 0x25ef2114ba6e736c
    .dword 0xf20ab3059b33d947
    .dword 0x759aaeee431162a4
    .dword 0x299bf22d86cec133
    .dword 0xc7495df9237c9540
    .dword 0xe4d4ad86235a63d5
    .dword 0x70d07ebab73b6062
    .dword 0x4f4c8db65c706106
    .dword 0x6697f21ec05a32a3
    .dword 0x1da77d913d90fd27
    .dword 0x34c8d03ab7d9365c
    .dword 0xae7024edb7ee1a9a
    .dword 0x117746184e34fa77
    .dword 0x3a4548f21b3c137b
    .dword 0x524550a465a24e8a
    .dword 0xedb924d87e0b6723
    .dword 0xf48fe7d31997e8f3
    .dword 0x0b83da502fcf9616
    .dword 0xcf39efd70e2af641
    .dword 0x05f5e71b98f6a644
    .dword 0xc09f025ee38d62a7
    .dword 0xaeecb544377054cf
    .dword 0x7e94f5ab08e2fad3
    .dword 0x874e263fb4345622
    .dword 0xb9559250d09dfa6c
    .dword 0xe31e1292f6d0ac1d
    .dword 0x7139bed19cf94bc1
    .dword 0xa9b576d757aa5ae1
    .dword 0x464a8296d67e8ecf
    .dword 0x9cfd717d1e39a54c
    .dword 0x2c354a1bb150a78d
    .dword 0x38d9431f18610c9f
    .dword 0x3bb42d9d66531daf
    .dword 0x732701337eb9d1c8
    .dword 0xc02823ec60bdadce
    .dword 0xf9333f742b2935f2
    .dword 0x3c593e7f3b51d375
    .dword 0x489cbaffd1f559af
    .dword 0x8c09786b766b5e3c
    .dword 0x63bc6601947678f5
    .dword 0x73a26890363f89c2
    .dword 0x42041769b705fbf3
    .dword 0x7f0fad3b5482909f
    .dword 0x1c66eed297f7634b
    .dword 0x36beb903e8d424ee
    .dword 0x142fab55fe909103
    .dword 0x03f207910bd4f091
    .dword 0x01569570cc2534b4
    .dword 0x7afb6462db8ae021
    .dword 0xe38a59aa51cfa14e
    .dword 0xd910ddd76215f679
    .dword 0x4986f3a6948b82b1
    .dword 0x322578ebeb391d06
    .dword 0x28fa361a6661b877
    .dword 0xd3005630e149a837
    .dword 0xa5632a15c23105d9
    .dword 0xcb320db826fb5e56
    .dword 0x07cc0424e9e6ed7c
    .dword 0x63243e5303e2e7c4
    .dword 0xe055af1c252a66d8
    .dword 0x8ae63ab1aa311156
    .dword 0x909311ed0e9f654f
    .dword 0x4111329a61263fdd
    .dword 0x145b523821464b6d
    .dword 0xa6f38e3e767fe953
    .dword 0x4dabb96dd708f3a0
    .dword 0x03b27030e7f524f3
    .dword 0x89778fb7091489cd
    .dword 0x8660194d0f93fb05
    .dword 0x21013eefd733230a
    .dword 0xeef208450af5e8d2
    .dword 0xc7e21846460a02ec
    .dword 0x6eb8f85f1e10553b
    .dword 0x30ab1c2e174e3f4b
    .dword 0x7fe9da2007124b2f
    .dword 0x215c1c0ba3340d96
    .dword 0x477e4a80be9f0a63
    .dword 0xd12ff4bfafd03fb9
    .dword 0x312218d0d87abbff
    .dword 0x72904d18a9bb6dcb
    .dword 0x546e197b63c3817c
    .dword 0x4499e3afa18d58b8
    .dword 0x42850da8f8375d93
    .dword 0xa2b73a66a4401dab
    .dword 0x3ed43ab33e3b4290
    .dword 0x968240ef0f683985
    .dword 0xc9b8056fef6709e9
    .dword 0x2cdeec51972ab68b
    .dword 0x6db076bd59805a17
    .dword 0xb2b3d2229af865df
    .dword 0xa36cf2b98f6d0aaa
    .dword 0xf819b75085ad0c99
    .dword 0xe7b128fd0f90e49c
    .dword 0x8c0354be5a6d1efc
    .dword 0x89c08e1c69a36e9a
    .dword 0xb62e96933309cdb1
    .dword 0x8951d454e14e939a
    .dword 0xeb7fec926c931d1a
    .dword 0x11f10c60a9921b68
    .dword 0x446056bfb6aafae5
    .dword 0x9c546496be47cc7a
    .dword 0xf8ecae24b89b02f9
    .dword 0x128137eac090bc84
    .dword 0x2d75c843406797b6
    .dword 0x18b8a008f9f59771
    .dword 0x0f078f6c26a89353
