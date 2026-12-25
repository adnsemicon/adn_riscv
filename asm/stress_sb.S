.section .text
.align 2
.global _start
_start:

    li x17, 0x5648b302f3c1b078
    la x4, .Lmem_mid
    sb x17, -49(x4)
    ld x14, -56(x4)

    li x18, 0x3ef13b66bc501db8
    la x22, .Lmem_mid
    addi x22, x22, 618
    sb x18, -1469(x22)
    ld x21, -1474(x22)

    li x2, 0xc2ae0628c43c6b47
    la x30, .Lmem_mid
    addi x30, x30, 1850
    sb x2, -328(x30)
    ld x6, -330(x30)

    li x29, 0x3d32fe5b2cc47c6c
    la x7, .Lmem_mid
    addi x7, x7, -1136
    sb x29, 260(x7)
    ld x19, 256(x7)

    li x31, 0x92e2253a8af6044c
    la x11, .Lmem_mid
    addi x11, x11, -74
    sb x31, -2(x11)
    ld x2, -6(x11)

    li x31, 0xd9ae2f9b59a0dda3
    la x5, .Lmem_mid
    addi x5, x5, -1749
    sb x31, 887(x5)
    ld x24, 885(x5)

    li x24, 0x0c62c31b55efc513
    la x6, .Lmem_mid
    addi x6, x6, -1437
    sb x24, 1888(x6)
    ld x21, 1885(x6)

    li x16, 0x9cf9a81d6ac1f9d6
    la x2, .Lmem_mid
    sb x16, -1899(x2)
    ld x25, -1904(x2)

    la x2, .Lmem_mid
    sb x2, 977(x2)
    ld x15, 976(x2)

    li x9, 0x8f090afd335d82a8
    la x2, .Lmem_mid
    addi x2, x2, -1461
    sb x9, 994(x2)
    ld x18, 989(x2)
    .quad 0x0000000000000000
    .quad 0x0000000000000000
    .quad 0x0000000000000000
    .quad 0x0000000000000000

.align 3
.Lmem_buf:
    .quad 0xba637dfd370221cd
    .quad 0x915070cb22af5809
    .quad 0xdc89360ab5bdd046
    .quad 0x506eba6b199ddd16
    .quad 0x8b8bf5aa290be342
    .quad 0xa0837968cddfaeed
    .quad 0xec26039276f37b96
    .quad 0xa94003b9dea5bdaf
    .quad 0x05ebfcf87fc3c01d
    .quad 0x7a7a2c9e8ad95a38
    .quad 0x0357423a1159a5bf
    .quad 0x51df3b217448aae6
    .quad 0xe72a5e50929d50ed
    .quad 0x5be2e843eaa038cf
    .quad 0x69545dd458846908
    .quad 0xec59022cfb731c82
    .quad 0xb438ed8a24a6f416
    .quad 0x1be532a01fcd3951
    .quad 0xfca5942c767ba728
    .quad 0xa8560489e084e7cd
    .quad 0xe0a6b393cf945448
    .quad 0xd35ed27b534f470d
    .quad 0xfe5963efed4f3324
    .quad 0x2a9a43c9d82b693f
    .quad 0x11f9461aa59537f3
    .quad 0x055bc3b06291473c
    .quad 0x8107173dfa856690
    .quad 0x000fb0e171aa012a
    .quad 0xc1675716aa445df6
    .quad 0x22812e759b46f370
    .quad 0xca8017944be070a7
    .quad 0x4dccbd7e47fb0a11
    .quad 0x79deaac90f4a24a4
    .quad 0x0fbe43d3799844ef
    .quad 0x263c4c07917a0ef0
    .quad 0x003b0b22cd2ed4ed
    .quad 0x988ffa947f4190cf
    .quad 0x097c035369698474
    .quad 0x1dd313e63e506bb3
    .quad 0x63785011bac6b256
    .quad 0xf74143b5ac023a9f
    .quad 0x8628ec5989aec8af
    .quad 0x9520391f072e4dfe
    .quad 0x4ec2df89e2e71adf
    .quad 0x01bf3c78f30cf479
    .quad 0x05c19fd2d3962f8b
    .quad 0x87e14dc63db98b63
    .quad 0xfb8954bcdf7d6e0c
    .quad 0xa2f2b45fb718fdba
    .quad 0x4740909b62912b90
    .quad 0x5d27a3eba0b814d5
    .quad 0xf5730519b98b5fb0
    .quad 0x369367890167ca1d
    .quad 0xe6b7aefb9d978a88
    .quad 0x6dcbb79cb882c10d
    .quad 0xb8db7ded36ae98ce
    .quad 0x809ad97a73dc270f
    .quad 0x0ca05fd7c4dbacc1
    .quad 0x211fc16de105be99
    .quad 0xcf0ab8b6dd8c798a
    .quad 0x9fdf99178a881701
    .quad 0xa4cf150b453dc46f
    .quad 0xefdc1bba08bf2595
    .quad 0xda22e6f1d923dcb9
    .quad 0x6570c79018d2672e
    .quad 0xf202e59b18713d32
    .quad 0x7eaddeb40c50f714
    .quad 0x9940fc33efc70bd6
    .quad 0x264a3f6e7d6aa740
    .quad 0xb33e7e3d1c82e302
    .quad 0x4020bf8c7d1001f7
    .quad 0x0f68b0ec2ea84ffc
    .quad 0x8852a7061bbff6ba
    .quad 0x125b574776efa1d0
    .quad 0xefce6d9e2ee81b1a
    .quad 0xf9f45f8a56583219
    .quad 0xc05aaf72774584d5
    .quad 0x283733e988e89923
    .quad 0x7cd61fe0b5db4b28
    .quad 0x5fd95942bc0886be
    .quad 0xe34b0e7241d2c595
    .quad 0xc36b83e1b0405c7e
    .quad 0x4c2a0cabe380cafe
    .quad 0xdb973da9e76243cc
    .quad 0x2c1784617be1836a
    .quad 0x4d4caceda90ac2b7
    .quad 0x077214d585c865d3
    .quad 0x3e4061e52d241527
    .quad 0xbd991dec1acdee90
    .quad 0x13bfe8c16399e624
    .quad 0x4b9b66621f071847
    .quad 0xcfcfb602cae19747
    .quad 0x194a4b69b34716ed
    .quad 0xefee595440faba4b
    .quad 0x388226d1a986f60e
    .quad 0xc33df52b2c6b98cc
    .quad 0x5c894b50afc2d9f8
    .quad 0x731e1a4e1b6717a1
    .quad 0x52abbd4d197f5b3f
    .quad 0x8bc103fe85261bca
    .quad 0x724fc8cf10f7878b
    .quad 0x6f33523f952d76e7
    .quad 0x86978bea165308d9
    .quad 0x1cacac4a99fa628c
    .quad 0x9950765477c00407
    .quad 0x41a1c98078f57dec
    .quad 0x7712a5ad619e34da
    .quad 0x6101c74d7910c659
    .quad 0x18f1055462373602
    .quad 0x5571f3a360451364
    .quad 0xa01d17fcc8ba1512
    .quad 0x02af580db3b4748a
    .quad 0x2c78f9c211b16def
    .quad 0xeadc0882d10caad6
    .quad 0x6e3baacb7e0d10a3
    .quad 0x07a0f894deb5f3e1
    .quad 0xbb504df715e2033f
    .quad 0xaf863e68636774f4
    .quad 0x992045bd81da19a7
    .quad 0x0a27fd9f54874937
    .quad 0xffc9afcbd9067e50
    .quad 0x06e1b8c6c3452780
    .quad 0xa72763b781079240
    .quad 0x737a6bbf00382865
    .quad 0xd786aa76bf8ded91
    .quad 0x87ab701fdbaf86ab
    .quad 0x73d455ee2cd84e81
    .quad 0xb6c71cde4d7a6632
    .quad 0x13cfba03680d5215
    .quad 0xb9db67f681b698ac
    .quad 0xe951c2a59da36452
    .quad 0x6d52da4134592dc1
    .quad 0x7dfc4f335172a108
    .quad 0x6df9ce16c6bf89db
    .quad 0x643a6681a55a15d4
    .quad 0xa0852838aa5bef89
    .quad 0x91f0390907e6f5a0
    .quad 0xb901c79fb5444e40
    .quad 0xa41d234a877034dc
    .quad 0x1a25c6698edd8e6a
    .quad 0xc40ce7a72bc9b7b6
    .quad 0x8bb81d9667ba1a21
    .quad 0x27a79083c93e7832
    .quad 0xef5dcd0af384c8ff
    .quad 0x3711fcda4133662a
    .quad 0xbe33125a7ea23c40
    .quad 0x57f22734233c66ca
    .quad 0xba3324a2b9450fea
    .quad 0xa37ca7e78c620c78
    .quad 0x1a66034ef3ac4a3d
    .quad 0x9882664f287e7d27
    .quad 0xa5862dbeb4a326ae
    .quad 0x7e2aba42ce9682e1
    .quad 0xefa1523404f3495a
    .quad 0x09a91ab34fa9f800
    .quad 0xa922ca16e37baece
    .quad 0x18fc756a8bd04a40
    .quad 0x7e2f6bfb44e6d46e
    .quad 0x28378533b8567b15
    .quad 0xdc74c49b6939a6b1
    .quad 0x5a114103405cb686
    .quad 0x52e20bd84b6ed8c0
    .quad 0x2f854fb040d2a909
    .quad 0x973450038625ab01
    .quad 0x36c128d0f48a1302
    .quad 0x9fa95f8adb23a897
    .quad 0x8a23f01b9e957904
    .quad 0x1bd3efaff0e2f076
    .quad 0x2802c4a99a907058
    .quad 0x1efe9dd5408f5a49
    .quad 0x0b5529ba33cfeb92
    .quad 0xaff4c528af7fcab0
    .quad 0x855426e923203ff2
    .quad 0xa15d6a04c01b72fe
    .quad 0x95320289f88a4674
    .quad 0xd398d412e87e0ab2
    .quad 0xae7dff8dc30fa36f
    .quad 0xf1004d44a1b225ad
    .quad 0xad7d5d6cb839222c
    .quad 0xbc9deed37418f392
    .quad 0x8e786b5ca42614a6
    .quad 0x1d7f340bea9821d1
    .quad 0x8f0418d08a3f4b47
    .quad 0x3f426e2ec24c41d9
    .quad 0x6ae8f34f2d7b12c3
    .quad 0x999c33d26bf9d31c
    .quad 0x2a758ef8c44b9ef7
    .quad 0x540529c50a3c9aa5
    .quad 0xcc2510a0b0d1e2a5
    .quad 0xdc5f892403335ba4
    .quad 0xc1525ddd521e7a90
    .quad 0x2b981372b5cac48e
    .quad 0x5e51ee5625ce47e9
    .quad 0xdb634169d35ff2f2
    .quad 0xdad2921a3f361d7b
    .quad 0xa939fa21de3d06c7
    .quad 0xe6fd11f49521b5ea
    .quad 0xe665304d0ac14ec9
    .quad 0xca868ae0b6a9ea1a
    .quad 0xed401b9fba702de6
    .quad 0x6b33641cd4a28e9c
    .quad 0xe128aca7d9c165f7
    .quad 0x2803ccc1a7ff10ab
    .quad 0x96107c89539077ed
    .quad 0xa026806f36d9ef8f
    .quad 0x7b2bf0383e5f2747
    .quad 0x45101907481b30aa
    .quad 0xa477ca4995fec2c1
    .quad 0x815b349f84c22ff8
    .quad 0x915b13b8b7347a2b
    .quad 0xc123e73feeea9f4c
    .quad 0x805d59e8e82048d0
    .quad 0x7b7784d9e74125a2
    .quad 0xc0c57b33394ad6af
    .quad 0xdf170304e0c2f2a9
    .quad 0xc1773e0fdf6bc93d
    .quad 0xd7d49a6df979ff41
    .quad 0xb59036952978aad1
    .quad 0xfb6fb7b910d711b4
    .quad 0x3fda20fc90c2aa36
    .quad 0x238567de746ecc67
    .quad 0x2b08814760479798
    .quad 0xb27d36a50542ef37
    .quad 0x1813fed7dcb31220
    .quad 0x0e985395bcf1fb15
    .quad 0xe847c4ba08bf72d3
    .quad 0x8f9e68dbd78c40d7
    .quad 0x0e1df62ad377cf99
    .quad 0x7f828ee69cb9c7c9
    .quad 0x76da6cb9c0c5fa40
    .quad 0x0631266db9cbe00b
    .quad 0x7e0d8e4aff7c1151
    .quad 0x48899002432d095e
    .quad 0xbb088f0c469c017d
    .quad 0x7a8ec5676197955a
    .quad 0xd78c24e81e7c2bf8
    .quad 0x4f8977821678d960
    .quad 0xa18944fde4637e2f
    .quad 0xda5e5637609059bf
    .quad 0xf1be497b6f71d114
    .quad 0x3c34d8e63265ca56
    .quad 0xfe4ec66b86f52f2c
    .quad 0x11aaf161275672f2
    .quad 0xf7ab067eb163a363
    .quad 0xb7e59e08dab88ee8
    .quad 0x4a085f4bb9d589ce
    .quad 0xcb872c5b34d2893a
    .quad 0x19ed2178ec6a061f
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
    .quad 0xc3b0f1855984a91e
    .quad 0x2307eca644ec5f56
    .quad 0x5ba21656389d608c
    .quad 0x28cad88659ffb729
    .quad 0xbe0c59fcfde5e0b9
    .quad 0xf9c94d75c3d3e435
    .quad 0x1ad139ed1a8e5c95
    .quad 0xff513b47bb47d1ea
    .quad 0x325be76efb4c6fbb
    .quad 0x3c46aa894db01fad
    .quad 0xa249856ad071736d
    .quad 0x0a8edb3b10c78785
    .quad 0x5516ed33f0fc1537
    .quad 0xe04c7b629a1e8293
    .quad 0x609befb8bb66e698
    .quad 0x5d7132bb36a2592e
    .quad 0x9c5e47f3e063a767
    .quad 0xb4de4602af471e4f
    .quad 0xc1b3a17413a3c161
    .quad 0x77beb12875814a04
    .quad 0xaec2202e54fe63c9
    .quad 0x5512c0824ae6a4ae
    .quad 0xc77a0d47ae29b0ed
    .quad 0x04e4e60a859d4b2d
    .quad 0x82a12783e276c378
    .quad 0x20fd2192160bc81e
    .quad 0x052a53ea2a5d3b3e
    .quad 0xd4bbfcebecffc433
    .quad 0x3f712ca106c18623
    .quad 0xc05dfc78344d8983
    .quad 0xfba3ba2be2a29044
    .quad 0xaeed15aeb367c674
    .quad 0xba6298fabaa0013f
    .quad 0xff50f4276e940fba
    .quad 0xa3b93cb54f4219ad
    .quad 0xf7b26cd12f66407b
    .quad 0x602af7b11b53479c
    .quad 0xe5f14e87f524f6e1
    .quad 0x864ce86d86ae9397
    .quad 0xfc4c60710249ca74
    .quad 0x327305309cb97989
    .quad 0x37edc9b9111b7a83
    .quad 0x5028095a28e7057b
    .quad 0xc673490c342d989e
    .quad 0xb9839c2cc99d2a0c
    .quad 0xcdb73d0851143efb
    .quad 0x431e76ca3aaf25ac
    .quad 0x645f1fb758e65f75
    .quad 0x514fa117b7b77f99
    .quad 0xd3e881940c826df5
    .quad 0x3334395d7488c4f2
    .quad 0xae7e18eec124193b
    .quad 0x761181021c17261e
    .quad 0x27caf3b4e73f1023
    .quad 0x6084763763c08825
    .quad 0x5056ce3e351c40a4
    .quad 0x3cf102de56d9fc4b
    .quad 0x7783bddc7eefad50
    .quad 0xba8411db661fcff3
    .quad 0xf9440fa1f4e27dc5
    .quad 0xf5e4207b011cc378
    .quad 0x5a0d6c30774e0fe6
    .quad 0xd47df12fa4ab16ac
    .quad 0xe5b3c99aa231286c
    .quad 0x565843747b36767e
    .quad 0x715631350e02d989
    .quad 0xad21e937647faf5b
    .quad 0xb25f740a9bb9f93b
    .quad 0xac36370094765878
    .quad 0x7cef93de79c9bfdb
    .quad 0xaff912e4b54448f3
    .quad 0x0f6197c249a1b02e
    .quad 0x766eb2ab80b86365
    .quad 0x17f156c93b5d21ca
    .quad 0xed054a5da49e5010
    .quad 0xf3f432ae4d73e699
    .quad 0x29be950da5cd7c00
    .quad 0x36094624737216be
    .quad 0x29a9837144723dd1
    .quad 0x4d7eca998aa7b9b6
    .quad 0x64688565b99d8ead
    .quad 0xf10cd8ced891961a
    .quad 0x3031ba7501bd1b35
    .quad 0x9924495e909bd8d0
    .quad 0x038052897ae2be87
    .quad 0xa289956c4afc67e3
    .quad 0xbddd6224ea301286
    .quad 0x43f75451c68ee751
    .quad 0x8dddcdb7cc0f4442
    .quad 0x13bd509e427730bd
    .quad 0xe77fc2cae896aca8
    .quad 0x63ef2fbcc10ffb50
    .quad 0x91db28eb0bec8ba0
    .quad 0xfa04da898d7050db
    .quad 0x09d31c32b2c7e22d
    .quad 0x323c5984f590ef64
    .quad 0x791dc884b20b7cbc
    .quad 0xf9fcce74eb4f8604
    .quad 0x375dd217c3282567
    .quad 0x52d7ee8c6509a153
    .quad 0x7cabf5da4c89fe34
    .quad 0x8311e7e99fa4a22d
    .quad 0xb5c33df44194dacc
    .quad 0x437c1c4bce4e6aab
    .quad 0x292d84e19a621503
    .quad 0x6775d448656b8b2e
    .quad 0xded864dd7ff3f3fc
    .quad 0xdd9e049de31e5e2a
    .quad 0xcff43db8dbaa782a
    .quad 0x39c280398e8e2aaf
    .quad 0x681545973c42077e
    .quad 0x726bedaa99041e6e
    .quad 0xb727c45613344cc6
    .quad 0x63217043c33d27a9
    .quad 0x005a575b0e6ce56a
    .quad 0x309d96aeb0bab062
    .quad 0x5a20ed21da68aa72
    .quad 0x1b07c7d732744002
    .quad 0x09a23012b2a56068
    .quad 0x78c9f0b1e0c76352
    .quad 0x30e56039d2bcf711
    .quad 0xab45599c0de9e11f
    .quad 0x50d3f2882db999ca
    .quad 0xab5d3fb70af36ad7
    .quad 0x8161017cd5abaaab
    .quad 0x34c80e2e416f5bdf
    .quad 0xcd86ab0430e1d528
    .quad 0xe64c50966866d85d
    .quad 0x86d1a125f6b7411c
    .quad 0x92e4148f109e298d
    .quad 0x417594102dfa3b9c
    .quad 0xf3f0a1f80b8be96f
    .quad 0x253824bbd32383ae
    .quad 0x0387a0c7d95a5a21
    .quad 0xc1efb1c7b7c910ae
    .quad 0xcac4b1f5d05c2083
    .quad 0x97877c170f20ec11
    .quad 0x373ad67b8de2ecaa
    .quad 0x2cd141e6bfcf3aae
    .quad 0x23dcb4dc53e58526
    .quad 0x2c221881deac73b9
    .quad 0x676eedaeb0130033
    .quad 0x9456985bf428de14
    .quad 0x004c4f06c601a2fc
    .quad 0x94813b7300b637be
    .quad 0xd615669df6acb6e3
    .quad 0xd0b21839554231eb
    .quad 0xed734e218187ea7d
    .quad 0xc2ebc76ba58676c1
    .quad 0x3718b3d706d4b79e
    .quad 0x146a0d4cd003b17f
    .quad 0xbd3d94ebc5419998
    .quad 0x76c718b67b67bbab
    .quad 0xe5c1899412f77101
    .quad 0x2bb92e5de5887ec5
    .quad 0xeecba4ee45119ef7
    .quad 0xf97016fa84dca373
    .quad 0x04b54eb1d3eaa1b4
    .quad 0x69fc8caacaf35d81
    .quad 0xd861b152ffbf7f31
    .quad 0x95466de84a931359
    .quad 0x959a81a28f702678
    .quad 0x2e64ad843346e1ef
    .quad 0x192673c251d6a555
    .quad 0x9304182cba393179
    .quad 0xd13a37fa4a860ca0
    .quad 0xb5261a5cf4a14549
    .quad 0x334fcd3d4da6c4df
    .quad 0x84cd5c3190abb775
    .quad 0x032627631c8449fe
    .quad 0xd240cf3547ca7864
    .quad 0xf078a9a4352023b2
    .quad 0xc2485ddc376b3e5d
    .quad 0x8accbf123c3e0509
    .quad 0x32d70b73ea1b31f0
    .quad 0x7f96012bddb9c80e
    .quad 0x6627862a514c9c0d
    .quad 0x9aad54c1c9c8f6de
    .quad 0xb96907757b633491
    .quad 0xf65fb930fe26e61e
    .quad 0x5f1e820d1ac99d9c
    .quad 0x77352800133416d4
    .quad 0x79c2c11b40936093
    .quad 0x0f496638bb9ccd40
    .quad 0x551f48e90529dc0c
    .quad 0xb11c43057a7e0bba
    .quad 0x3f1b0c2e02b5c26b
    .quad 0x20248c878ccc33f6
    .quad 0x650424a40c9ead79
    .quad 0x3b43e1f1189cfdce
    .quad 0x4cc1afad0d850907
    .quad 0x5eb44fa29dbb8dbf
    .quad 0xe2693aec1a47b9bb
    .quad 0x46905c7318aece64
    .quad 0xb84fdecf47de6db0
    .quad 0x273ec876e108d905
    .quad 0x89fccafa3c415506
    .quad 0x9b2a6d7dbe7f2775
    .quad 0x7a3cec9c27f1f0db
    .quad 0x696f7c3d0e48cf59
    .quad 0xb720aef270adf7cb
    .quad 0x0320e84007b73127
    .quad 0xa01e8b8954c04f96
    .quad 0x4c590a396f384286
    .quad 0x0d3b987a7cef7335
    .quad 0x70f48d18b8a28f9a
    .quad 0x6ccf173b517d59be
    .quad 0x06876d8ea120f727
    .quad 0x47e67f442b26a980
    .quad 0x3d9649195cdaa956
    .quad 0x2516bcc6115cfbf0
    .quad 0xb29376b99cb18ef9
    .quad 0x652d7af851c5c02d
    .quad 0x8abd6d6c8a965afe
    .quad 0xb4064c8695b40323
    .quad 0xc17ef3544f3fc34d
    .quad 0xc3e4d47287d9c6df
    .quad 0x5df4a993528bd9d8
    .quad 0x7ced970ecd40f09f
    .quad 0x9dab07792411a13e
    .quad 0x6a886b2435a312e9
    .quad 0x1a86f7a837159807
    .quad 0x14c21acac09f6134
    .quad 0x2bf780d2ecb1ad26
    .quad 0x03c2ac5be76c8c4a
    .quad 0xf3759041a2908e24
    .quad 0x1535f76f0576abe3
    .quad 0x87340d657445ebb4
    .quad 0x91d442d6d3a57c5d
    .quad 0x2f87e55012ccef43
    .quad 0x86fe1a875bed00db
    .quad 0x8e5fac61ca97a697
    .quad 0xe7cd0a6ca1aea04c
    .quad 0x2ef343f22c5cb021
    .quad 0xfab755bfbc837a1e
    .quad 0x1365c1606aa80bcd
    .quad 0x1bcd26ad764c95f1
    .quad 0x00ae6308f2b7bc24
    .quad 0xc56ebe807b517d52
    .quad 0x5d68bbd5a59eb248
    .quad 0xbb826f4d675bba73
    .quad 0x9576023424d519b2
    .quad 0x239d77075d230000
    .quad 0x3c95bd9999305ec9
    .quad 0x53908f1263bc5d0a
    .quad 0xf5964ee7305588f2
    .quad 0xe6b3e8b7caa46694
    .quad 0x87dbd524e9cbd72b
