.section .text
.align 2
.global _start
_start:

    li x4, 0x9618d38304650931
    la x31, .Lmem_mid
    sw x4, -1196(x31)
    ld x22, -1200(x31)

    li x22, 0x8a566103d11a1ca0
    la x1, .Lmem_mid
    addi x1, x1, 2047
    addi x1, x1, 93
    sw x22, -2048(x1)
    la x1, .Lmem_mid
    ld x1, 88(x1)

    li x6, 0x1ef0e27cb6ed901c
    la x19, .Lmem_mid
    addi x19, x19, -2048
    addi x19, x19, -88
    sw x6, 480(x19)
    ld x4, 480(x19)

    li x1, 0x7fffffffffffffff
    la x20, .Lmem_mid
    addi x20, x20, -1787
    sw x1, 1779(x20)
    ld x16, 1779(x20)

    li x6, 0x76e6d16741455901
    la x2, .Lmem_mid
    addi x2, x2, -882
    sw x6, 1746(x2)
    ld x14, 1746(x2)

    li x30, 0x5f8b1716ddf82aa9
    la x8, .Lmem_mid
    sw x30, 2000(x8)
    ld x11, 2000(x8)

    li x12, 0xda372023c3a51784
    la x7, .Lmem_mid
    sw x12, -520(x7)
    ld x18, -520(x7)

    li x15, 0xffffffffffffffff
    la x8, .Lmem_mid
    addi x8, x8, -2048
    addi x8, x8, -1586
    sw x15, 1910(x8)
    ld x24, 1906(x8)

    li x31, 0xe79f497a41392cc6
    la x22, .Lmem_mid
    addi x22, x22, 1250
    sw x31, -214(x22)
    ld x11, -218(x22)

    li x19, 0x42e70c036176155e
    la x28, .Lmem_mid
    addi x28, x28, -1367
    sw x19, -1(x28)
    ld x18, -1(x28)
    .quad 0x0000000000000000
    .quad 0x0000000000000000
    .quad 0x0000000000000000
    .quad 0x0000000000000000

.align 3
.Lmem_buf:
    .quad 0x9368a2ccabe26f6f
    .quad 0x8a7c0b3828ca81a1
    .quad 0x99173a76dfdbeed6
    .quad 0xef207b6714e55d7c
    .quad 0x7a149ab7711c5555
    .quad 0xed7ae145afa1be43
    .quad 0x515737ce5d332cc3
    .quad 0xd1c59097132a5ff8
    .quad 0x848c3f99896ac971
    .quad 0x38d7742c3755eec2
    .quad 0xe976be6faa71ac95
    .quad 0xea7fc9e3b138731c
    .quad 0x5ae0a15f25721f3c
    .quad 0x8a53c7ce57c4a26b
    .quad 0x8304f7ad8437d608
    .quad 0x2bea91288b9c8c5e
    .quad 0xe4a5a202e615a41c
    .quad 0xa2a340782a752dc7
    .quad 0xc2c95b14e0914924
    .quad 0x962ff47e3102dfbb
    .quad 0x34d84096345e5b47
    .quad 0x0819c7a08a67cf9d
    .quad 0xa2cc6362915aeaf5
    .quad 0x3022c28e6a25d399
    .quad 0x75a36ff4f8739ba8
    .quad 0x54bff7af690b4658
    .quad 0xd79e72c9ae05021b
    .quad 0x50d25fdb07647d39
    .quad 0x2dddbc95d1c79522
    .quad 0x3b3bbe73204a1d08
    .quad 0x6b1cdd74e5264e18
    .quad 0x7cac8e498dd2649d
    .quad 0x8256c6de2c54e306
    .quad 0x1fe132071e4214ff
    .quad 0x9554a1d7d2d92d72
    .quad 0x041fa35c191de20c
    .quad 0x774dae8b9e84f0af
    .quad 0xe0ba68f42da622ba
    .quad 0x8bb122bb15674a1e
    .quad 0x23cf07ad1693e623
    .quad 0x034cf2b1b2f0b802
    .quad 0x687eac3bfb274a14
    .quad 0xd0304c1dce0726b8
    .quad 0x472d7aa4d9f35bbe
    .quad 0x5864250030c7c881
    .quad 0xe5d03e5fd75e5507
    .quad 0x70489132a735ce55
    .quad 0xa2dd3386e6d37822
    .quad 0x7d2c8f57c56b2434
    .quad 0x76afb939c93bba4e
    .quad 0x7e68fdf799dede4f
    .quad 0xa1b14f7477b1673d
    .quad 0x9291084ed7f25b8d
    .quad 0x1a2c512042fbb530
    .quad 0x572626145628f20b
    .quad 0x74e207a410408dcc
    .quad 0xaed269cd91028a6a
    .quad 0x6343d08ee06917b8
    .quad 0x64f2973f47c6b422
    .quad 0x116f921454e38a99
    .quad 0x230e34444d64cef7
    .quad 0xa6ab90f142707261
    .quad 0x051b04d6ab2c2e8b
    .quad 0x2e2c331f25973678
    .quad 0x9e6f8a6e2ff13709
    .quad 0xdc53b10861ebf159
    .quad 0xec7023d71ff63a83
    .quad 0x675f0c083f5eb938
    .quad 0xb6f76d452bbb5517
    .quad 0x5893c75c4abf4cd6
    .quad 0x875e35229ed013d1
    .quad 0x65e7d09820de2438
    .quad 0x1d7d7891e8b05e22
    .quad 0x9d8284d5ed6f74e6
    .quad 0x5cc92339615ed801
    .quad 0x0359bcd33a706db3
    .quad 0x366eba2f1a12b118
    .quad 0xc1d9fb2ab013fb4d
    .quad 0x14080ea061a806b0
    .quad 0x91f66b540771ef0b
    .quad 0x5ab1c52b5df6c26a
    .quad 0x1dc44c4662e72dbc
    .quad 0x9d124909237db892
    .quad 0x2a6e1967c01ee04b
    .quad 0x35bbf82d37868671
    .quad 0xf141241d7735b4af
    .quad 0x87afdb9b385e16d3
    .quad 0x7613cf6d2e608549
    .quad 0x7beba03941e5ca5a
    .quad 0x643a20a3398afe6a
    .quad 0x04d3f7bced2fcd83
    .quad 0x1fb1cb7f0323af92
    .quad 0x2c79fef0fe26149a
    .quad 0x3be003f70ce675fb
    .quad 0x5188f74dffbc82e7
    .quad 0xf2e38fea50c780dd
    .quad 0xda6574c5e7e69ab8
    .quad 0x6aeb1a691b5fcc41
    .quad 0x238388e878fb647b
    .quad 0xa33b3ee6d13a9056
    .quad 0x45cb2f0d0a29de24
    .quad 0x5b70f50493e8a642
    .quad 0x35b97531b1ad072a
    .quad 0x57c9f9d88a468cc2
    .quad 0xfda06f067eff0296
    .quad 0x4862e83f230411c1
    .quad 0x4a6ad226b80e0d37
    .quad 0x05b3ba5df41664c9
    .quad 0x5d077cdcffecf2f9
    .quad 0x7ebdcce2dc998353
    .quad 0xc2a38144074a2b51
    .quad 0x99c9be0dfc2d654d
    .quad 0x3b7236f4c98fa348
    .quad 0xfd16c74c3b7ffc80
    .quad 0x8f3249ff0cc9d06e
    .quad 0x8be5f159a910c0e0
    .quad 0x2e2ed7b64b56f4f9
    .quad 0x7c1681b8d0acbf3c
    .quad 0x8ca9bff94b56ba95
    .quad 0x310f10791180febb
    .quad 0x2f5a1f231f9bf4ff
    .quad 0x91552493e37b7849
    .quad 0x5215951d01662624
    .quad 0x81516c8221dba06c
    .quad 0xbe693aafe5ba2c3b
    .quad 0xbeabf47c25ed6abf
    .quad 0x322752610d132396
    .quad 0xd76477d92b007e44
    .quad 0xd2f241833963834a
    .quad 0xdf45e1bb2684e73f
    .quad 0x395b14d4a87dd2ba
    .quad 0xa56d9fe288bafcd6
    .quad 0x3e01bd9ee86b6175
    .quad 0xb7d8a3573fff8ef7
    .quad 0x927104a0bdf86b65
    .quad 0xe8d1e57749606c87
    .quad 0x9db14e7d844e496b
    .quad 0x6c7d9d76f0482322
    .quad 0xd7afeb073bcf288e
    .quad 0x90e364fab84a3ec8
    .quad 0x60ed18f7263b2ee3
    .quad 0xaa3678b19628bbc4
    .quad 0xb8542468ad46d554
    .quad 0xc2b1137295c1b4dc
    .quad 0xec46680620374a9a
    .quad 0x2ceeb0e7a9528f3f
    .quad 0x62479a9162e95401
    .quad 0x27ceabe080cbd3e7
    .quad 0xeb8bea89f7af0320
    .quad 0x1d81c1c1a8fb178f
    .quad 0x8758326691a2e9a6
    .quad 0x8abeac8320be1e0d
    .quad 0xa9db402b314c2ec8
    .quad 0x2a8274d4e25923c4
    .quad 0x3b2f667a7bfc7cb8
    .quad 0x10e19afe7822916b
    .quad 0x52df70fcf6b2a5b3
    .quad 0x0f39fae5e5c8d0b5
    .quad 0x2003a9107f1b52d0
    .quad 0x24cbcf64722d9d8a
    .quad 0xdad9d737814567dc
    .quad 0xc4ee1183d8a7df8f
    .quad 0x65ac91138907aa28
    .quad 0x645a3fe7d5d6ba5f
    .quad 0xeebbe74b1c8aa6fa
    .quad 0xfe4463a5cbb8f084
    .quad 0xe255c73df87400dd
    .quad 0x2a1dc97007ecbb9e
    .quad 0x31f9b4e2e1a82953
    .quad 0x90930b459c96530b
    .quad 0x447950da3f8d97fa
    .quad 0x61791fef9fd4c719
    .quad 0x0ae69cee47645c2e
    .quad 0x7b2d685b095abe41
    .quad 0xf7863a9e7207bfe6
    .quad 0x14a90ea7a43e84f8
    .quad 0xc211a784c6904987
    .quad 0xe2bba2b16e9152b0
    .quad 0xdd77f02421f679b4
    .quad 0x364f99656f66711e
    .quad 0x9ece0ddbd8564e29
    .quad 0x0046b59804a90231
    .quad 0xbf910c3a44be3a58
    .quad 0x3cbe87db05c42381
    .quad 0xb7ac2dca26d86c5d
    .quad 0x345505a9db75821e
    .quad 0x78d3de7fac61e3de
    .quad 0x443a4dac92bf52b3
    .quad 0x28d9d7b0a4ee84b2
    .quad 0xbdfbc975807bed07
    .quad 0x46b559c831095959
    .quad 0x63bfbe805f5f68c9
    .quad 0xfd7e5f899ed3f1f7
    .quad 0xce63a203043da99d
    .quad 0x6026e7bbc7958b20
    .quad 0x127c57d7c4326bae
    .quad 0x8b2ba01ee01c26f6
    .quad 0x6f0969c9bcacf6a6
    .quad 0x0041335a4bacd499
    .quad 0x1e7cad8a4c94e3f1
    .quad 0x322cb776f88ba5ba
    .quad 0x1fb2a6d7793ad5ce
    .quad 0xa64bbfde5beca67c
    .quad 0xa85cb28038f4f0f4
    .quad 0x9ddd38fde45c1023
    .quad 0x2a09f46cddb3978f
    .quad 0x021e09fb9c469955
    .quad 0xa45602fef6f6addd
    .quad 0x605c594e628f4a40
    .quad 0x0ba3a50193ec8a0b
    .quad 0xa2866735289c5cd8
    .quad 0x8a58dfe8df80942b
    .quad 0x275ad604e78a2331
    .quad 0xa1c537bffc2426e6
    .quad 0x7ae20ce440fa74fc
    .quad 0xf449aaff9ad14d7d
    .quad 0xfea5d16cf84454cb
    .quad 0x64c9831eb8cd31e6
    .quad 0x1955cb0a22cefa76
    .quad 0xfcb98f2b5c2aa0df
    .quad 0x72751884bfaf12ca
    .quad 0x3edebdcf9c9fd657
    .quad 0x9af38e4c47e39af7
    .quad 0x2af8af362f8554b8
    .quad 0xef6b0bdc72e64f19
    .quad 0x71f95c2ea55a44fc
    .quad 0xf94f6d2031c9a288
    .quad 0xa3ca3b5d650f0c69
    .quad 0x313a3e7a11f72def
    .quad 0xe1ef2f99b3dc4836
    .quad 0x6dfac825cec6e500
    .quad 0x703443622f9a1c20
    .quad 0x13327e310d2852d1
    .quad 0xa9559d070c7932d7
    .quad 0x277addeaded0b0d1
    .quad 0xd661867ae544f828
    .quad 0x6edba3f2248a6d3f
    .quad 0x30937ef0fc4bb3fa
    .quad 0x641061809a84b19b
    .quad 0x196bd2dc86f09888
    .quad 0x6fb597715200cdb6
    .quad 0xc8562814ea6d4ddb
    .quad 0xd28077bea98a5dbd
    .quad 0xf8ae4cfec8dfd19f
    .quad 0xc1c8e31dcf0d2e12
    .quad 0x941e4535e59081f3
    .quad 0x48ba6db46260b6d3
    .quad 0x308611ebb00bd88b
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
    .quad 0x0b2d1b3a6b99f23e
    .quad 0xc1afbecf08647cbe
    .quad 0x4047655053a43af8
    .quad 0x7f0c0c6f60a9e142
    .quad 0x162714da4b2e0b6d
    .quad 0xd2570921532fbfd6
    .quad 0xca101faac697fb9b
    .quad 0x243e7b6190f95bc5
    .quad 0x156c9c9f0d887fae
    .quad 0x2ec06c4e0ebb0539
    .quad 0x7dc24256d21ef7c7
    .quad 0x6c55a70656991e56
    .quad 0x0a88875fbc642bbf
    .quad 0xe3da7a2871d19632
    .quad 0xe61d86171f0aa3e2
    .quad 0x7c97b110bb5f9135
    .quad 0x33d422f641123a27
    .quad 0x2ae247a96089a29e
    .quad 0x391cfcaa6e05359f
    .quad 0xdc090db6bd152c14
    .quad 0x6351b2175dd213c3
    .quad 0xb329effec22df333
    .quad 0xb2fa133219300a34
    .quad 0x9ce7f6b07855105e
    .quad 0x668eaf1be360b5f0
    .quad 0xca67792e53afcb2a
    .quad 0xb866d024a7716cd5
    .quad 0xdc270437f5eec1c9
    .quad 0xe8828ab5bff8f23d
    .quad 0xae265989a32779a6
    .quad 0x0e0384df3abf10f6
    .quad 0x43f83b7013cea577
    .quad 0x0eac0013bcfca1fb
    .quad 0x36906509929342c9
    .quad 0x36f343cc6ed047d1
    .quad 0x9fc258cb8c421bc4
    .quad 0x320eb7a1bb186cf3
    .quad 0x096efc16f6ef82b3
    .quad 0x4ec7cf0710d54610
    .quad 0xc15d887aa445f5f7
    .quad 0x9f610d61114ad0e6
    .quad 0x87cb82f100c93d79
    .quad 0xf98df693aac0ac2e
    .quad 0x069d3fa9cfcf87cb
    .quad 0xad420a9dc0970b86
    .quad 0x252ccc79cee91908
    .quad 0x2851577273410463
    .quad 0xa3a69ee60ca3ed85
    .quad 0x0bf727fbdfed3d61
    .quad 0xdbfe641fa719aa6a
    .quad 0x3d4f0506c490ca33
    .quad 0x32728b313947c9ca
    .quad 0x07ee38888c1b6eb6
    .quad 0x3e5ca8c673d07a41
    .quad 0x3a8d70b26ca75878
    .quad 0x253166f6a5e9b8e5
    .quad 0x0e9f01445ddbff55
    .quad 0x8ca9160b863a9717
    .quad 0x6f6dad485b06a27b
    .quad 0x08f4d642f826fc67
    .quad 0xe8f37811cf784f00
    .quad 0xbf25692d5bc392f5
    .quad 0x38762a220220882d
    .quad 0x923f50bf7abd2dd6
    .quad 0xf937cf906707b949
    .quad 0xb0d4133d3729facc
    .quad 0x47dc925c78710738
    .quad 0xeda33eaf2b5b827a
    .quad 0x5e6c6b47da2dee5e
    .quad 0x4ab132d6a6982db5
    .quad 0x1b6f1268e505268f
    .quad 0xca8e44fb01ba1573
    .quad 0x863125a7952e0fea
    .quad 0x6687a8068b2c4525
    .quad 0x8eb1233cff94e56c
    .quad 0x9832b68a64b6cf33
    .quad 0xdc3eab899120bca6
    .quad 0xa0af7d739612ab9e
    .quad 0x1c7b90a4dee1dadc
    .quad 0xb869151d2171fbb2
    .quad 0x4738686329cabd7b
    .quad 0xf61cafdda2be3f2a
    .quad 0x0b90280c5c3df0d0
    .quad 0xcde22bdcc6431e06
    .quad 0x31a20c3f488c44e5
    .quad 0xa2d07a046263f687
    .quad 0xa124acf8db254378
    .quad 0xd34f0006e70ccd78
    .quad 0xf7411d4d1310e533
    .quad 0xda92954975b8bcef
    .quad 0x0c55bd86f47d670e
    .quad 0xaede2124276335bf
    .quad 0xf879b0700cf1f33e
    .quad 0xec7f882c27d2cf45
    .quad 0x7412d73823e015d5
    .quad 0x2c155834f0d93be5
    .quad 0xdd6a50ebe831aab2
    .quad 0xf3e045c8263e4496
    .quad 0x2c082d67dcc02f0c
    .quad 0x23e3a59a9139a3b8
    .quad 0xfbe66ae0506798c8
    .quad 0x3c65682e934f5e95
    .quad 0x1fdb3b1d9bc9fe14
    .quad 0x40a1e0cd5cbbb7d5
    .quad 0xffd629ef1c59cb6a
    .quad 0x2d00e1e30c6a50c7
    .quad 0x0de167101ea3937c
    .quad 0xe46d809c9e8bf1d4
    .quad 0xb2dccb77c2a60e7b
    .quad 0x0c045c553d1616c5
    .quad 0x241c74db4ccececc
    .quad 0x0183a8558bf9765d
    .quad 0xa9a3cfa8b0011e94
    .quad 0xeec0a3742c9a356c
    .quad 0x081d00c175384cc9
    .quad 0x0344f0f16e6362b0
    .quad 0x2e0541ae1f75dc69
    .quad 0x0a2228ae146a75a3
    .quad 0x0b874d5bc9116fb9
    .quad 0x7a635e7a5606d532
    .quad 0xf320692bd4f5056f
    .quad 0x7330b3609b60a519
    .quad 0x45409057c8701950
    .quad 0x7b700f82be86b2b8
    .quad 0xd803c4878e31b460
    .quad 0xe6fa2f3819f61203
    .quad 0xca854229822e96f7
    .quad 0x8fdd04edaef35028
    .quad 0x9cdfd1cdcbad06c1
    .quad 0x392667153f8cb291
    .quad 0xc3701d9e4f8e2145
    .quad 0x69f912958d3f6438
    .quad 0x05cc915e7acb7023
    .quad 0xc6a3166d4bfc9cf7
    .quad 0xb70e0cf593cc4c43
    .quad 0x703923f17b406154
    .quad 0xb955ca8033b8284c
    .quad 0x64ad34e1aaa3e7bb
    .quad 0x25d68ee3d1b23811
    .quad 0x2d72a5d2e86f5ba7
    .quad 0x2cd8b929ceccfb54
    .quad 0x5152f27a10f487ad
    .quad 0x37c8be36d3fce93b
    .quad 0xb1a93d787fc8f76f
    .quad 0x19245c0f010a2f1e
    .quad 0xbd7b48fc57caa36e
    .quad 0xea2d25c0d0ae31f5
    .quad 0x07857c4ccf122f97
    .quad 0xeb2d5b67e25129cc
    .quad 0x5113be5a83e637ed
    .quad 0xaad9c6969ff8a8ad
    .quad 0xcad260093ff70084
    .quad 0x2138acacf6f02eab
    .quad 0x9dcaedeb337c342d
    .quad 0x59297d658680d05d
    .quad 0xbb05d91635d299b7
    .quad 0xda54894cdcf07cbb
    .quad 0x28f4fa5355a9996a
    .quad 0x6a1bc342c270dc4f
    .quad 0x710a2511d62ea8d9
    .quad 0x2b54f1fab1e11079
    .quad 0x5c8c449264a8eec5
    .quad 0xc628e42a5f9ef2e5
    .quad 0x43cf2c334de3c28c
    .quad 0xf7a7972e31ea7199
    .quad 0xf6d795e5e8ceb872
    .quad 0x5a9ac6b3cb758241
    .quad 0x5add667b1dca5eb6
    .quad 0xa8fe22699d0468e7
    .quad 0x2a59be2fb27cc2bf
    .quad 0x939acf99bc2f60b6
    .quad 0x4682831b25c68d88
    .quad 0x2cc0fb6dd0cea767
    .quad 0x87374892f11ca597
    .quad 0x4311fd2b86a4173b
    .quad 0x3e80f2199121461a
    .quad 0xa1e7d7ef39453e7a
    .quad 0x34c1c45f771e35b3
    .quad 0xacaa807ea768c1de
    .quad 0xadf49d064026aed1
    .quad 0xa772813b456cd1ae
    .quad 0xab24b63cfab8ac3e
    .quad 0x5091acd37de96c46
    .quad 0x2bfb5db5ed6f4cf5
    .quad 0x5e657246faf8e87e
    .quad 0x0100049f4f5dd46c
    .quad 0x032fb7a8a7b05c42
    .quad 0x994b567887d7d6f0
    .quad 0xc16126a46198ff2c
    .quad 0xfbc2d7be68a812c7
    .quad 0xb3246cd8488f19d1
    .quad 0xf1b65300f0929d35
    .quad 0xfd749e7c5acfd656
    .quad 0xe7e77be2252c14b0
    .quad 0xae6d6f6220f8091b
    .quad 0xfc54d9f49239b481
    .quad 0x158b7f391dfdf118
    .quad 0x933c74c4930c7377
    .quad 0x16acc11b9f086fc2
    .quad 0x1a945b28c34d284b
    .quad 0x2e26bcaad0fa6047
    .quad 0x5c6258913941c1f1
    .quad 0xe269a5f6d71dc32c
    .quad 0x38666bb70e0b308e
    .quad 0x5e8ba02bf6123271
    .quad 0x6a666190695834db
    .quad 0x8c2b446dc7d352ad
    .quad 0x700ea5a540cd9226
    .quad 0xd780184663f49e8a
    .quad 0xcf3309efa76a874c
    .quad 0xea510e6e037e7327
    .quad 0x886a60cab9fb2287
    .quad 0xece26e56fcb21cf5
    .quad 0xb47db6a9ab336cbe
    .quad 0xc0d849e1587627dc
    .quad 0x75940547c20ecceb
    .quad 0x92d95d64b52e4487
    .quad 0x62eed424fce838ac
    .quad 0x5b817a4c12687fd1
    .quad 0xe50dc45894bce426
    .quad 0x1b3cf59aa24ece1e
    .quad 0x726b140a59933bb6
    .quad 0x1daf6b6248716154
    .quad 0xc6c2db806c0b67b4
    .quad 0xc961fba849f70a68
    .quad 0x7b30d02cad48bf3b
    .quad 0x759b2c396ecc7306
    .quad 0x307eac3d24d64b80
    .quad 0xd2c7342cca4c122e
    .quad 0x5fe23665fe79eca4
    .quad 0xbf30ee4e98ba2e9c
    .quad 0x664ef5fb30799a03
    .quad 0x8494d20123fb6b43
    .quad 0x0805da1f51b8bb7c
    .quad 0x868beb152b3d8ece
    .quad 0x13bd54981b3fb3b2
    .quad 0x9f43144ba25b0633
    .quad 0xea54d043b35d7788
    .quad 0x03b1cae0358a54d3
    .quad 0x7c2cbda6a01a2f4f
    .quad 0x50335b5bc9adc963
    .quad 0xd371bd1b787fd1ca
    .quad 0xdcccaee2dac85fb4
    .quad 0x2c3a08b66bdc8450
    .quad 0x54a0625b999d0611
    .quad 0x3e4b0978b9cde955
    .quad 0x082aa17ad7ee94f0
    .quad 0x4b4fc51fc66b6f25
