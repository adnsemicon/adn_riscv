.section .text
.align 2
.global _start
_start:

    li x1, 0x0000000000000000
    la x27, .Lmem_mid
    sd x1, 1608(x27)
    ld x11, 1608(x27)

    li x4, 0x8000000000000000
    la x11, .Lmem_mid
    addi x11, x11, -1965
    sd x4, 549(x11)
    ld x16, 549(x11)

    li x19, 0x4822432b0aa1aacf
    la x21, .Lmem_mid
    addi x21, x21, -1599
    sd x19, -313(x21)
    ld x5, -313(x21)

    li x24, 0xc2c1275e740d4c89
    la x25, .Lmem_mid
    sd x24, 688(x25)
    ld x12, 688(x25)

    li x16, 0xfcbc721c096abb37
    la x14, .Lmem_mid
    sd x16, 728(x14)
    ld x4, 728(x14)

    li x24, 0x6f1b267c7a6bab10
    la x7, .Lmem_mid
    addi x7, x7, 2047
    addi x7, x7, 487
    sd x24, -1350(x7)
    ld x26, -1350(x7)

    li x16, 0x27b62b6010f71d4a
    la x19, .Lmem_mid
    addi x19, x19, -2048
    addi x19, x19, -380
    sd x16, 1212(x19)
    ld x25, 1212(x19)

    li x26, 0xdb0418ca118bc523
    la x6, .Lmem_mid
    addi x6, x6, 1456
    sd x26, 0(x6)
    ld x19, 0(x6)

    li x3, 0x37185aa80cb24999
    la x6, .Lmem_mid
    sd x3, 640(x6)
    ld x8, 640(x6)

    li x16, 0x484e0bf7f7f413f7
    la x21, .Lmem_mid
    addi x21, x21, 9
    sd x16, 79(x21)
    ld x15, 79(x21)
    .quad 0x0000000000000000
    .quad 0x0000000000000000
    .quad 0x0000000000000000
    .quad 0x0000000000000000

.align 3
.Lmem_buf:
    .quad 0x4ce3dd240beb7f26
    .quad 0x130e06e853d902a9
    .quad 0xe06276ff7b4fc402
    .quad 0x7bee040471ee0f82
    .quad 0x5d5f7b020c6a558e
    .quad 0x7cf5861f77135b4f
    .quad 0x04ac62905c858cf0
    .quad 0xeaf2ba2f580ff4fb
    .quad 0xb0c555263240a709
    .quad 0xcdaa375dd02efd29
    .quad 0x127b4c822707a847
    .quad 0x13b55ae7e8b1691d
    .quad 0x4ff11913de236a9a
    .quad 0x6836d155d9e21c81
    .quad 0x507031156938bcb9
    .quad 0xaf5ee11e43ab490f
    .quad 0x84277219ada23583
    .quad 0x453102a0aabb16cb
    .quad 0x62f38f931f989a21
    .quad 0xe3ebfaf339abc2ea
    .quad 0x1553086abcf64663
    .quad 0xc9d81fd77949ec65
    .quad 0x2ddb8b362353a83b
    .quad 0xdffe9e9b8f90cf9d
    .quad 0x8a8f879983f1f573
    .quad 0x3d18c9fa5a6935ba
    .quad 0x178a00ad4870d678
    .quad 0xc273cb4bc15301f8
    .quad 0x70dfda1a297ff4b7
    .quad 0xc2550d845e18d7ce
    .quad 0x712bb13bcd2eee76
    .quad 0x656d11e5374128dd
    .quad 0x4a23f2a60c1125f1
    .quad 0x00ae219742729600
    .quad 0xa7e53b6d555200ef
    .quad 0xc04b51da2f213b29
    .quad 0xc7c10aeb48b58594
    .quad 0xec35b7999b9a0eeb
    .quad 0x4a2ec9c8613ebe7c
    .quad 0x4c70cbe534030c94
    .quad 0xc2381217b35e741a
    .quad 0xf24b45895b68a3c4
    .quad 0xddd9e193b16cd01e
    .quad 0xe6e075467dc19cc6
    .quad 0xfe92b65548b595c3
    .quad 0xaab50e77e224481b
    .quad 0xbb07216341d3bf30
    .quad 0xf3ab1663719d97c0
    .quad 0x373a7b2ba6e9d2cd
    .quad 0x3645c1e0c65513f0
    .quad 0x4caa414834763878
    .quad 0x0985b45561fdc417
    .quad 0x00e49930cc73ff0e
    .quad 0xa3e9ffb48eafc5e1
    .quad 0x5fe4e12e1c97b317
    .quad 0x5887402963388f57
    .quad 0xe2a4ff93c4916940
    .quad 0xabc413643993ab49
    .quad 0xbc718106110f4112
    .quad 0x3ab00c7a08d391ec
    .quad 0x867f21b7a214a95f
    .quad 0x8e269fbca3eab7ce
    .quad 0x5fab79b3ba1a952d
    .quad 0x69c6a248c8044652
    .quad 0x51c2160bb36dcc8c
    .quad 0x54bf6adbf987757a
    .quad 0x8b9d1020d455c831
    .quad 0x0ee10cae4c0afd60
    .quad 0x470e2515c21337a3
    .quad 0x7431655141b0f60c
    .quad 0x6046ecf7a7c62420
    .quad 0x909d461298646173
    .quad 0xc58da60863b99df2
    .quad 0x8ee74c1008ec8a75
    .quad 0x9c6eb263dd4f7bcd
    .quad 0xc9b2506ff8f45824
    .quad 0xacacfe20d14731f5
    .quad 0xe1905196471418c8
    .quad 0x86f87b3309d9788d
    .quad 0xaef72ad8c6a9d41e
    .quad 0x414fd3e03c51ff94
    .quad 0x0f2254b0e0a9b340
    .quad 0x615cf8d2bab2a7d0
    .quad 0x378a3e2bae204a57
    .quad 0xd7adb22456ccfb74
    .quad 0x4745b0f674341ffc
    .quad 0xf6086aa1fe505825
    .quad 0xcf5e8e46c0949d85
    .quad 0x4c57e90c619a5073
    .quad 0xec261b4e189df2a5
    .quad 0xfee474188b668a9b
    .quad 0x8533e324f1737b17
    .quad 0xc1f902f5aeaf03fb
    .quad 0x3034566fc25c2bd4
    .quad 0x2a0e421cca11a03f
    .quad 0xdde89da8efb21448
    .quad 0x84b29eadeaf65e8a
    .quad 0x42b74244718f8334
    .quad 0xc1ac15b6042aca60
    .quad 0x8f291c7b6cf6c628
    .quad 0x55c8ba9f082c2f01
    .quad 0x29b17884f751ea81
    .quad 0x0d85963651a27912
    .quad 0xfeaa4427302357b4
    .quad 0xf07acfa9ce6c4fa8
    .quad 0x6ab6b27ac3b68671
    .quad 0x3aaf44bc79566090
    .quad 0x8f6a91657a399a1f
    .quad 0xe3367eaca89d80cb
    .quad 0x150b6679a7091203
    .quad 0x5973d2dbc6345591
    .quad 0x6ea32526b6b8f7a4
    .quad 0xb75450c82b56bd97
    .quad 0x8ac7b90896a8d2be
    .quad 0xe2e708adaca5de4b
    .quad 0x1bba7fb15994c990
    .quad 0xfcff5009db570581
    .quad 0x11a5fd2354882a15
    .quad 0x0cee6d52363dab71
    .quad 0x221d5f5f1f06efed
    .quad 0x345106061e39f3d2
    .quad 0x541d65cf8e82dd7d
    .quad 0xcc6a055d9ef0fc8d
    .quad 0x77699e8323f53623
    .quad 0x4f994c4860c859cb
    .quad 0x02d25860d95cf39e
    .quad 0xc5bce586c7ecdd34
    .quad 0x25735efc74ccf8de
    .quad 0x79f8f8235f555e97
    .quad 0x77d962118c091c7b
    .quad 0x7a64feaba07a5eb0
    .quad 0xe74f0a3fab8fb6e7
    .quad 0x7187db4dbdf8dc52
    .quad 0xd66ae83af48aec62
    .quad 0xe5c756a46735765a
    .quad 0xb808e684f2b6de6c
    .quad 0x09c62f1614aeee62
    .quad 0x8c8b93358efba8ed
    .quad 0xa5e2ddc15ab08197
    .quad 0x53b2aba121645b1f
    .quad 0xd4dc15717c8d7c5d
    .quad 0x00ba3eee69ac90dc
    .quad 0x1f675f9259702d3f
    .quad 0xf46169430f8cb659
    .quad 0x3ff13b5a59caf550
    .quad 0xaeae0e0b34617ab6
    .quad 0xbd50a1b70d14dcbc
    .quad 0x61d74853a45683dc
    .quad 0xbc6452964ab0c9db
    .quad 0xbce979ec86db7896
    .quad 0xa6d67bc66770c847
    .quad 0xaef76a5bf2f11581
    .quad 0x22a8463c0ad46923
    .quad 0xfdc22f830bef0671
    .quad 0xd60d557edebf6034
    .quad 0x35e296c0c3c62286
    .quad 0xe9b3f469dae5482f
    .quad 0x39bf0ff2b73fd930
    .quad 0xe3b45c8d97e48ddf
    .quad 0xbdee5b5a62ebee37
    .quad 0x5245ad509e7b735c
    .quad 0xf904d29958ce46ee
    .quad 0x9aa572f47314ec3e
    .quad 0x099c52de5e074132
    .quad 0x0a70688acf1e4280
    .quad 0x1561ec6d1f657992
    .quad 0xbea618e2de5d57e7
    .quad 0x97cfdf37cf8b052d
    .quad 0x26b2a6e51185decd
    .quad 0xf5a6e0c00de8d206
    .quad 0xca0efcdb06c9af5a
    .quad 0x02a2fb8019360356
    .quad 0xd0d82e03f5e65190
    .quad 0xc55d6d0168848b64
    .quad 0x512f106ee47ec87e
    .quad 0xaaf42bd99629e4ba
    .quad 0x8c78b1553e5a77b3
    .quad 0xe9e6bdaa867c3636
    .quad 0x3298d00b3c14eecb
    .quad 0x768fbbd0fe3b98fc
    .quad 0x9ecf525573a4a1dd
    .quad 0x6635962770660509
    .quad 0x0dfbfa240363f1e2
    .quad 0xe51201c6c562ad4f
    .quad 0x4cdf2b0ec8c1b82d
    .quad 0x49fa22b33460c8af
    .quad 0x3eb0211fb09efeb0
    .quad 0x45d64883dcbcc2ba
    .quad 0xddc3f717519bc4b2
    .quad 0x95b155da40ffcd85
    .quad 0x900f4425d9a07e8a
    .quad 0xcdce9850a9baf0e1
    .quad 0xc23cc81bfbcc2198
    .quad 0x58f98531b4fe4a11
    .quad 0x434204ec12ae5f34
    .quad 0x335a1fe789cba087
    .quad 0x6a0ca2ffd07d73d5
    .quad 0x94d0bef228bddb8f
    .quad 0x25619ded6e1aa0a4
    .quad 0x908f3a8afcaf0dd7
    .quad 0x63bdf8fe38fb251e
    .quad 0x530003a502c2cf55
    .quad 0xfb12f2606106db42
    .quad 0xb02609931167dd4d
    .quad 0xe4222e046f70982a
    .quad 0x94648d8ea5e49b45
    .quad 0x8313ee8f1e5a1dc4
    .quad 0x3c8cf3ac7f35abe1
    .quad 0x10c11b067ad97ffe
    .quad 0xc11468b4e6c55523
    .quad 0x4f82b1652c8b83aa
    .quad 0xaa2ea153910a041c
    .quad 0xb42cf85add2a8c85
    .quad 0x91de9cdf43572242
    .quad 0x582df01150240e35
    .quad 0xb7b51881e8b3ee69
    .quad 0xe3fdb128aefed625
    .quad 0x8e97cab53a02c7a7
    .quad 0xc3de9ec3f645bb25
    .quad 0x6260dec8991bc802
    .quad 0x1cba118ff12cfbe7
    .quad 0x3a481f8b486adfff
    .quad 0x41b82617b2395aaa
    .quad 0xdb12c83e66c1d814
    .quad 0x913f57738ba8f4f3
    .quad 0xcee343b777492fe1
    .quad 0x47193a1cd2a58ae5
    .quad 0x312868148e271c34
    .quad 0xfd3d57e634c8e3a1
    .quad 0xbc46ad74dedc55c4
    .quad 0x2d2e983af62cbc4b
    .quad 0x8a122e28d3c5903a
    .quad 0x3c5e2b5831cdc584
    .quad 0xa042ea974f2ff5b8
    .quad 0xef38b8bcc9792d4a
    .quad 0xd8ad450d1308b524
    .quad 0xbf98467610aae010
    .quad 0x3b0fe00a431ae34f
    .quad 0x94bccabd35c5c976
    .quad 0x329c76e75d83ad7a
    .quad 0x2692e555d9782b9c
    .quad 0x27365a21a6456ba5
    .quad 0x63fdaca4f7759a4f
    .quad 0xe251a3c974e0e7d6
    .quad 0x86b00f11102a7120
    .quad 0x2776642a977993eb
    .quad 0x31f9f08b35fccf0d
    .quad 0x758484c7798a69af
    .quad 0x0000000000000000
    .quad 0xffffffffffffffff
    .quad 0x8080808080808080
    .quad 0x7f7f7f7f7f7f7f7f
    .quad 0x8000800080008000
    .quad 0x7fff7fff7fff7fff
    .quad 0x8000000080000000
    .quad 0x7fffffff7fffffff
.Lmem_mid:
    .quad 0x8000000000000000
    .quad 0x7fffffffffffffff
    .quad 0x0123456789abcdef
    .quad 0xfedcba9876543210
    .quad 0x00ff00ff00ff00ff
    .quad 0xff00ff00ff00ff00
    .quad 0x0000ffff0000ffff
    .quad 0xffff0000ffff0000
    .quad 0x57421e60246e3d13
    .quad 0xfc2b29d5e7f3e480
    .quad 0x0a3817710e02fe1c
    .quad 0xabdfd1bdce811a70
    .quad 0x819d6e2d35214178
    .quad 0xb5e8b105dbab7bd0
    .quad 0x265be993d91e4fd1
    .quad 0xceb336d3355f8d80
    .quad 0x97a80867a82f8b36
    .quad 0xe2fae6f3c26bdf65
    .quad 0x9b5b01bd21aad2bd
    .quad 0xc5851e27ca2df7f2
    .quad 0xd0cbebd27548d9e8
    .quad 0x0b72e94fd4c155f1
    .quad 0x50b5b45a9590b214
    .quad 0x3b0ce13074baa2f5
    .quad 0x167a898433166764
    .quad 0x46037899638d7620
    .quad 0x05f61dce171e92af
    .quad 0x84f951275afad15c
    .quad 0x294bf0bdb4289699
    .quad 0x4edda83a53d8b802
    .quad 0x784418b379566a15
    .quad 0x1afa4d4042540180
    .quad 0xe4441f34760a3f22
    .quad 0x4c4e6801e16d222f
    .quad 0x875338235c31a40b
    .quad 0x6a78acb83765da56
    .quad 0xb8429abf17c80986
    .quad 0xc133d1a9dc1e137a
    .quad 0xd75e6faee83ded0f
    .quad 0x4a733075da1bcfb5
    .quad 0x3a008bb3c42fa22f
    .quad 0xbc3bc70ec12ad83c
    .quad 0xc2f00a1768eccb2c
    .quad 0xf706f00247ae571a
    .quad 0x1c124870eb9fff78
    .quad 0xd98a682e3744d28c
    .quad 0x34d626a891056b7f
    .quad 0x6dbcb73846c71619
    .quad 0xf2f1ca4959d557f9
    .quad 0x00d2f2800246d893
    .quad 0x7a1c9649a4538037
    .quad 0x1f3443df51b0eb34
    .quad 0x5f69d480eca92ca1
    .quad 0x3c73d6b0b6344720
    .quad 0xb7d6eb748d839dad
    .quad 0x18beecca130acb37
    .quad 0x08a539f11bec4947
    .quad 0xe832eb7369878d4f
    .quad 0xd0bd83aff1a6f903
    .quad 0x4ece45f1f8f999ab
    .quad 0xd8f6bb050d28bc12
    .quad 0x917dcd66d62e6aa2
    .quad 0x9e40a5c6ee627065
    .quad 0x5aaf09180d4f6f5a
    .quad 0x2edb5aa2ea9437a5
    .quad 0xdd743fb35576b16f
    .quad 0x53578da0723744a2
    .quad 0xa4c8336802283ca7
    .quad 0x0948296974d76986
    .quad 0x85775b22b334577c
    .quad 0xa6d4822a81c7d5a9
    .quad 0xa3df8d72a4c9a853
    .quad 0x0e168f96c1a746d2
    .quad 0x1bc2d4f86747fbe4
    .quad 0x6c0e5413cc7fedbd
    .quad 0xf19ef12ea7182e1c
    .quad 0xeb1e4056afadb16c
    .quad 0x83abeffdfe369e06
    .quad 0xf1f89677cc005911
    .quad 0xa97c218119463f06
    .quad 0x594f5b27cda9f123
    .quad 0x6e141ec7621b1e9b
    .quad 0x1a0e7a80dd638960
    .quad 0x4cdba4fe250b2b7f
    .quad 0x39552737621126b6
    .quad 0xfbf3cb88db1459f8
    .quad 0x73a60e856104bfd4
    .quad 0xa480f1e09de3eaf4
    .quad 0xba755daaabaa2178
    .quad 0xe6e60e49968b3571
    .quad 0x615d1730a775025d
    .quad 0x8be1c563bcc20764
    .quad 0x69d220eb79b87b45
    .quad 0xd9dbed24eba6a229
    .quad 0x1f8480782a681952
    .quad 0xbe0727eba11c34ec
    .quad 0x0d62ce25ae1b83e2
    .quad 0x1f367faf38046bec
    .quad 0x7a59dd730fbcd6fd
    .quad 0x2b0fa6b25e05cfa5
    .quad 0x3a1b411fbbd7cf79
    .quad 0xa7f8c4b3968b6e7d
    .quad 0x7c658eaca61eebd6
    .quad 0xe40936f8f710c337
    .quad 0xb169eedf97c64f17
    .quad 0xc2176a260e67a7a2
    .quad 0xc89f54646a9192a1
    .quad 0x5f2f8f4377c71f92
    .quad 0x945ea1b7ca119df2
    .quad 0x915e6afdb8a8be46
    .quad 0xd131f746e6654d68
    .quad 0xb5d9d45747298f3f
    .quad 0x35cd7d2f2c8cf1bd
    .quad 0x7f7298359be851be
    .quad 0x38f8e051e8f8f1b4
    .quad 0x57e1dd5476b680f7
    .quad 0x36013eeedbad4f41
    .quad 0xc560c2d01fe8ef03
    .quad 0xe16bd7352dc1ca9c
    .quad 0xf978a91ebe96021f
    .quad 0x0db9dcd12cddd5f0
    .quad 0xcfc4640bd81fa090
    .quad 0x183f2d47efc701f0
    .quad 0x6fc504e4b7c4ed34
    .quad 0x1b2eccbe83e7cc8b
    .quad 0x308e968aa9c5be55
    .quad 0x9d3b65f8c5adc4c3
    .quad 0x98d23fd9cf3304b7
    .quad 0x38b8e0666775d6c5
    .quad 0x67bbbb72f7766128
    .quad 0x6f9649f613fefaff
    .quad 0x706b27e95f48283d
    .quad 0xae7fec7c727366aa
    .quad 0xe8183ee08c297f16
    .quad 0x9b109da56b98466a
    .quad 0xcd4b61c91ab0482a
    .quad 0xfbbf4079e188a5e8
    .quad 0x710fc070b1f40174
    .quad 0xeaedee8002dd040e
    .quad 0xee5193e6b63c869d
    .quad 0xa81286d68b1bc4d7
    .quad 0x0965eb626eeee2cc
    .quad 0x0f2d0143c8a98b36
    .quad 0xada7d8a76709eb5c
    .quad 0xd94972e00e6d6305
    .quad 0x73d568d3a63b9de4
    .quad 0x571b18fe6c48fec2
    .quad 0x972b7d1f0ec8bc28
    .quad 0x71f4ae349ff2e107
    .quad 0x4352bd1d7fdee1a8
    .quad 0xafd0451aeb0da26a
    .quad 0xa81525456dd10363
    .quad 0x7cb2ae63bab20c85
    .quad 0xcb466d02b27679c8
    .quad 0xf547b0082b282bb2
    .quad 0x95d992c2925e8533
    .quad 0x209053ed176fad57
    .quad 0x52147bcbebdd4e67
    .quad 0xad1ccacaefc1e29c
    .quad 0xf04f726714ab41ee
    .quad 0x3d56077565c43ee9
    .quad 0x0c8c060ee4e161c5
    .quad 0x57371eaa3fb9948b
    .quad 0x4d1def059dfb2cfe
    .quad 0x365b5ae6a917ee47
    .quad 0x5ee5c5afe1e39c92
    .quad 0xba5e3ae871062bdd
    .quad 0xf5359c5bad4e465f
    .quad 0x813a55d03092006c
    .quad 0x1f94a02535555684
    .quad 0x45c458dc1c567b63
    .quad 0xa06d6e3d6c1fcca9
    .quad 0x6b7423a2da5a8fa0
    .quad 0xabb82ac2a1a92a15
    .quad 0xec90a4d34ddef46d
    .quad 0x3f85838cf8047ef7
    .quad 0xce96f4ab203f6b0b
    .quad 0x4484320347a49ab8
    .quad 0x3c666d23e34be90d
    .quad 0xf76a8983e99bb35e
    .quad 0x1e11234003db57ba
    .quad 0xcdd070c9af16398b
    .quad 0xc68df2de0bb71f1c
    .quad 0xdd1b1cf6e8ddfe8f
    .quad 0x55a0aa83aae60fa1
    .quad 0x228ddc2985320555
    .quad 0x9f052207187fc24f
    .quad 0xaac6edf0e4d0a253
    .quad 0xe40b4c83b8a69b22
    .quad 0x9871872d74a1a90d
    .quad 0x94912cf0527cb433
    .quad 0x10218137421ed535
    .quad 0xe00fbe3398964d25
    .quad 0xdf68210239c55882
    .quad 0x4c096ab9efa35c7f
    .quad 0x68ac0de6a89c9a89
    .quad 0x4d22d698dba18cbc
    .quad 0xd6b46c382a82714b
    .quad 0x2ff49a3fd1936f32
    .quad 0xa6fc7a0bd9e200dc
    .quad 0x3ff9218e4a7f469d
    .quad 0x247e105a2c1f35f4
    .quad 0x397004c4f4ace7cc
    .quad 0xe827f45677f0cafa
    .quad 0x7a3f0e7bab278f38
    .quad 0x5eca55dbe9c10e72
    .quad 0xd76dcc3ba98ef256
    .quad 0x939532c902949e34
    .quad 0x650861c95723286b
    .quad 0x5ea84dda0c2823e2
    .quad 0x3d70c7dbbe98418e
    .quad 0xc3af09c6505c4293
    .quad 0x060b447479e10977
    .quad 0x5ca2469c7ee09ca9
    .quad 0x1386ac2a84f52708
    .quad 0xdc9c192e10847781
    .quad 0xd04918b6efe4199f
    .quad 0xc0cdbc20f4799d7d
    .quad 0xddc6d66e248b9416
    .quad 0x70ae84550db22d15
    .quad 0x1730e33fedd62231
    .quad 0xb2627aaa5f3611ae
    .quad 0x4358ac2dc8f1a365
    .quad 0x27f7f80e3dcc98aa
    .quad 0x84261d394102d181
    .quad 0xa52f3cd8bb4b1603
    .quad 0x65de5ac85cfeca5d
    .quad 0xa77aadd67d826c1c
    .quad 0x2dfc719add821f4d
    .quad 0xca3c16b67f9312c6
    .quad 0x8993e5d254cb0c6c
    .quad 0xba1c758ad017d5dd
    .quad 0x32dbc96b6a43795f
    .quad 0x97039fba46f4c491
    .quad 0x70e82d3466798c06
    .quad 0xc31e96ec8f3e5029
    .quad 0x01a39a0116581e55
    .quad 0xd14aa15136cd5e35
    .quad 0x9be1387b5c3a6357
    .quad 0x086c33e5157586df
    .quad 0x9a65f1152ed86ee4
    .quad 0x9a94d3807d0cf573
    .quad 0x63a6f7187e965788
    .quad 0x3abfde9ba4c76b70
    .quad 0x7eacccef6c7abc1e
    .quad 0xe7e4433f5c9a977e
    .quad 0x7109ecc6bdee9683
    .quad 0x05a99dfd3cf48720
    .quad 0xc139e815845ce393
    .quad 0xa55460f12ceb9bc1
    .quad 0x2c0da933da77fa54
    .quad 0x2fbfc985772bfb49
    .quad 0x3a81ed3a926333d0
    .quad 0x1fc980b7ee113ca3
    .quad 0x67375e380c1107fb
    .quad 0x8461ad03a41efcfd
