.section .text
.align 2
.global _start
_start:

    li x18, 0x8000000000000000
    la x25, .Lmem_mid
    sh x18, 1670(x25)
    ld x2, 1664(x25)

    li x7, 0xf11d2d64e37f6f79
    la x31, .Lmem_mid
    sh x7, -1700(x31)
    ld x12, -1704(x31)

    li x30, 0x38a8ff1b6a56ecb2
    la x16, .Lmem_mid
    sh x30, -1390(x16)
    ld x5, -1392(x16)

    li x23, 0x44dbccb7f1ad37e0
    la x26, .Lmem_mid
    sh x23, -1476(x26)
    ld x6, -1480(x26)

    li x11, 0xc598d05541ff9ce9
    la x7, .Lmem_mid
    sh x11, -40(x7)
    ld x2, -40(x7)

    li x8, 0xc39fcf235267fdc2
    la x2, .Lmem_mid
    addi x2, x2, -393
    sh x8, 2047(x2)
    ld x14, 2041(x2)

    li x13, 0xc4d37078941d531e
    la x12, .Lmem_mid
    sh x13, 1514(x12)
    ld x25, 1512(x12)

    li x8, 0x5bb028dcee82b61a
    la x4, .Lmem_mid
    addi x4, x4, 9
    sh x8, -1(x4)
    ld x28, -1(x4)

    li x30, 0xffffffffffffffff
    la x27, .Lmem_mid
    addi x27, x27, 2047
    addi x27, x27, 230
    sh x30, -475(x27)
    ld x4, -477(x27)

    li x31, 0x38f35f856db1bdbd
    la x11, .Lmem_mid
    sh x31, 1548(x11)
    ld x9, 1544(x11)
    .quad 0x0000000000000000
    .quad 0x0000000000000000
    .quad 0x0000000000000000
    .quad 0x0000000000000000

.align 3
.Lmem_buf:
    .quad 0x8e7f0f9b145a3ade
    .quad 0x73e421ca32d2c980
    .quad 0xa374c6e41c97d1d4
    .quad 0xc7935a6e09cca981
    .quad 0xb190c234dc1ed229
    .quad 0x885d03f1013775ec
    .quad 0x92aa7313c7332408
    .quad 0x396076eae6f589f1
    .quad 0x0824ce7e3d541753
    .quad 0x7f9001389ac5de4f
    .quad 0x54ee332dab7f3a32
    .quad 0x30cdb831346f28d9
    .quad 0x1c7986acd4e422df
    .quad 0xb1b081ac074d90b1
    .quad 0x4ca1a5e7c31f5e73
    .quad 0x47da49cda0074d11
    .quad 0x1830ded5b39a0fc8
    .quad 0x5ee392fe2225785a
    .quad 0x6c7eecd27330007f
    .quad 0xd93bda26f9b6e211
    .quad 0xd4d22126544f9c20
    .quad 0xc07b875acce92366
    .quad 0xb771a6bbd23fd4cb
    .quad 0x820feecf0fe2777c
    .quad 0x157e6f374dc68c7c
    .quad 0x38fdb9f976bfbe12
    .quad 0x90d528fb28cd4a69
    .quad 0x96017979943094aa
    .quad 0x8601f95235b5fc2c
    .quad 0xc12abfba4ae2f2bf
    .quad 0xa7d10b5896aa3f90
    .quad 0x7844e83c92c6945f
    .quad 0xae252f1a49644bf7
    .quad 0x1952b79947cc9273
    .quad 0xa6afb35d8d2fba6a
    .quad 0x40fb46def39927c3
    .quad 0xfc32f949e3f9093d
    .quad 0x2d73d0e42942c6e3
    .quad 0xbfd2c77086bda8ec
    .quad 0x2a9cc5fd9819345a
    .quad 0x6dd1b98df485b892
    .quad 0xb10a21affe4d8301
    .quad 0xeef24e4f4d4d60af
    .quad 0x65eba70265afba91
    .quad 0xe8ca2fb13b5e3230
    .quad 0x697b37f02ae07cd9
    .quad 0x8fe4d8ec2be52d42
    .quad 0xd025a83dfd5ca302
    .quad 0x5487d0f78af4a5cc
    .quad 0xed20e53f3e796b02
    .quad 0xc734740437b9bd11
    .quad 0x49a530f6261cef9f
    .quad 0xabbcde70b421b90e
    .quad 0xa241b81913299ca1
    .quad 0x134a4d18d1822d98
    .quad 0x3d44353bb0e6a4da
    .quad 0xa600a1261d821cb6
    .quad 0xc0712fe54e0fce71
    .quad 0x21c7bba502b858e4
    .quad 0x6546790267e674c0
    .quad 0xf82588d8f9ba06ab
    .quad 0xa23c768bdb2eb5aa
    .quad 0x1fef89d30e6a4e18
    .quad 0x0d7762109a42fb64
    .quad 0x7722c31521bc8e8b
    .quad 0xe751f5b5651485a9
    .quad 0x4ac834b4dff5fdb5
    .quad 0x28b6a4733d08ef74
    .quad 0x3bec2d90787cd8de
    .quad 0x9595eecca320dab2
    .quad 0x9b0eacd039a8e372
    .quad 0x4053f2c0f982a230
    .quad 0xc3b1254b860e4991
    .quad 0xce8ad8a26affddef
    .quad 0x945c94e975e471cf
    .quad 0xb3df67f2903a1325
    .quad 0x21d40262480ba6e2
    .quad 0xa8b0201aa2f6d358
    .quad 0xdd2b03fb83534616
    .quad 0x210a48e8cf136629
    .quad 0x0847701de6b95022
    .quad 0xa25f0e7021772f53
    .quad 0x276f1234884116f5
    .quad 0x02687746958834e7
    .quad 0x40bc2c7f84b9a3fa
    .quad 0x8c7d370e8bc18f01
    .quad 0xb7d4a3f72c8e9afb
    .quad 0x58c36e9c08c87b9a
    .quad 0x7b1c90c3dfbc9063
    .quad 0xcf0866b28bb4f8f7
    .quad 0x2fba4d6e9ca902f8
    .quad 0x3b556e8ffecc8229
    .quad 0xa648849b534e4350
    .quad 0xc19df640e3117759
    .quad 0x2f39b15aa25b4253
    .quad 0x36065093b4eea8e4
    .quad 0xacddb246fffbcd4d
    .quad 0xdfa7b79c2c22d399
    .quad 0x90d19130cd85bc3c
    .quad 0xa9cb59ee7e3d0cde
    .quad 0xbcd64168fac2ffe4
    .quad 0x201859a03f567352
    .quad 0x0bf72207357a07c9
    .quad 0x55a9d73283a1454e
    .quad 0x3f2b7482cf1c3098
    .quad 0x750a032367834201
    .quad 0x43d62a11b7d472ce
    .quad 0xb66ba637dabb9f57
    .quad 0x1df9d2802ea4a927
    .quad 0x1642b2000b484d36
    .quad 0x494593fb094e2dbf
    .quad 0x0ce2df937f8557e5
    .quad 0xa14b627d1ec828e5
    .quad 0xcf7e92e44fe1f9cc
    .quad 0xfcf82399db8ac454
    .quad 0x5efd6c909a0fd01e
    .quad 0xef1055ddcc67f26a
    .quad 0x3d323b1958828b4f
    .quad 0x41aa9018363825fe
    .quad 0x30a25d4ce927e441
    .quad 0x56f6066d298215bf
    .quad 0xdced66b947624fe3
    .quad 0xa8d795b1ddf240d0
    .quad 0x52bf0b65bcf905ed
    .quad 0xead988f75cc3a598
    .quad 0x13faa8f1097ae955
    .quad 0xd85b4af836924cfb
    .quad 0x64d144ca2c626d0c
    .quad 0x753bbfa0a54aaada
    .quad 0x9ee47e7635b31287
    .quad 0x769f163c032aabc6
    .quad 0x60c215286580f610
    .quad 0x59337ee2f45bfbf6
    .quad 0x5efd7dcfaff39ce4
    .quad 0x7e18eea8e304fb0d
    .quad 0x998f58bed6cee8e4
    .quad 0x0220eea29a20f3bf
    .quad 0x409267b3a5d76252
    .quad 0x13ca6581bff58bfb
    .quad 0xa9a1e151cf9c8bb6
    .quad 0xfff7c837d9787a36
    .quad 0xeaa0e3f50eed82fc
    .quad 0x68294c266788aae2
    .quad 0x5fad7b9ff17e88b0
    .quad 0xb4ade7c0cc05d474
    .quad 0x2f52800566a8e8f5
    .quad 0xa37b12cd4dfc38ac
    .quad 0xc4be038d3200393d
    .quad 0x16ff87ed9d266ead
    .quad 0x4dcddcb1d9c409b7
    .quad 0x6cb6798207902047
    .quad 0xd286897009ee5dc1
    .quad 0x0179345f7534de34
    .quad 0x33f2ee686757dbc5
    .quad 0x9d299d488b9251d7
    .quad 0x79df9fe8d55735ca
    .quad 0x41978d78c983356a
    .quad 0x06106f3bd42adadd
    .quad 0xb1eefbaf992f789e
    .quad 0x359d02c2becf7230
    .quad 0x392d8cc4eabf3df8
    .quad 0xa7344190af2a33e9
    .quad 0xf3c293ca239e3534
    .quad 0x992d5488c3945b09
    .quad 0x54d03959b3ab5130
    .quad 0x3d455c00c8dd7ac2
    .quad 0x43623adba112bf09
    .quad 0x0920370d54cd8010
    .quad 0x4a3a2ce3629a9d07
    .quad 0xa1b4a1400473ac90
    .quad 0x069b96cd77cb65a9
    .quad 0x6cd79871f6676b9a
    .quad 0x1bff6601040ba6b7
    .quad 0x2c547a22d58fc225
    .quad 0xa98e0f60ef91d8d2
    .quad 0x04c881de3f8f8b4d
    .quad 0xeb41cbb8679d43e5
    .quad 0xff59cc30d608fc44
    .quad 0x71e13dc69b7891bf
    .quad 0xc710730c275585ae
    .quad 0x36f9927213b6544e
    .quad 0xc280fb7c30e22f96
    .quad 0x6ababc90d4586bd1
    .quad 0xede9336c90093e31
    .quad 0x93628896ee1f1879
    .quad 0x5ba32b29b1f7792e
    .quad 0xe3bcde6dd9a3cadf
    .quad 0x1001eeb25e0e0233
    .quad 0xc8ba9ad2b8af89a2
    .quad 0x324f826d3863b1b0
    .quad 0x20a8cdf118134b23
    .quad 0xee1847459a4d1ab6
    .quad 0x46ddcc14dae356ea
    .quad 0xfb53aa41ff4a551f
    .quad 0xb4c4285758ca6cd3
    .quad 0xbfb36a0aecc41f71
    .quad 0x53df0437ffa7398e
    .quad 0x438435f96cacf723
    .quad 0x5aff08f069984942
    .quad 0x3a58a35da913db3b
    .quad 0x745e053f132d871d
    .quad 0x380e2585cf2751ac
    .quad 0x46c00627a159c97a
    .quad 0x02a1834ea21464f5
    .quad 0x8253a490de8abaa7
    .quad 0xdc653e0f99708dc7
    .quad 0xef235252518f1f63
    .quad 0xf1b1a738306e67aa
    .quad 0xec46809af695a06a
    .quad 0x92f638d65bf3c2b4
    .quad 0x4de0e5b8ad226e88
    .quad 0xb374f21c5fcec1df
    .quad 0xa9525637327e7f02
    .quad 0x59d6de67f9e72036
    .quad 0xe4f4f01d529f6ae1
    .quad 0x8c680dcd8d8495d8
    .quad 0x44980f55ea6dbe5b
    .quad 0x682849b3f2eda252
    .quad 0x6083cfd916f0bef0
    .quad 0xbca5633f30cbc210
    .quad 0xba4cd0ed72e2020b
    .quad 0xd0dcff2f93d0e282
    .quad 0x376b29ca326585ad
    .quad 0x7aa2f6b4535378e0
    .quad 0x01456942707175fd
    .quad 0x0c5f1c3bd4059218
    .quad 0x20556e294cbf57fa
    .quad 0x63a8b35882be5383
    .quad 0x4b2e2abf122c4f89
    .quad 0x94edf6d78dcfd896
    .quad 0x529214f720d1648b
    .quad 0xe0786ba0527685c3
    .quad 0x79c9db5962de376e
    .quad 0xa14572d6e8a92624
    .quad 0x907b9040ab6aadde
    .quad 0xd1011bac25635e55
    .quad 0x38418fc741cdf9a1
    .quad 0x60849ad73f17fbbc
    .quad 0x91f90c35b6020d6a
    .quad 0x9d75ebbd5e58bd12
    .quad 0x892371449e05993c
    .quad 0x0ccdaa6fbf7c45f4
    .quad 0x768fec904d266cc8
    .quad 0xecea3ad98170ad42
    .quad 0xb2f48516d84f1537
    .quad 0xa52c45ea581e4249
    .quad 0x01563521fd21072f
    .quad 0x79e31c25263f312c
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
    .quad 0xc26cbc717f87d8de
    .quad 0x04e90dc4d145f1a1
    .quad 0xff5922d50851cf2c
    .quad 0xa7b0796b64185172
    .quad 0xecf6d4adb1476fdd
    .quad 0xbc10f99e6f87054d
    .quad 0xd638d703e2ffc5e2
    .quad 0x3477109d1b8bcff3
    .quad 0xaf4a3477d92b4b12
    .quad 0xb81579b66cc3b2c2
    .quad 0x5f31c52ed461427f
    .quad 0x7359b2956e445a66
    .quad 0x6ccb19986261cfc5
    .quad 0x7fcbf6e3101cba6d
    .quad 0x837329982eb21bf8
    .quad 0xf003d9c4affa2d2c
    .quad 0xf828080936c3de88
    .quad 0x1980996f2f945a49
    .quad 0x6cb7a063bb4904ab
    .quad 0x5c7cbda5c927673d
    .quad 0x2e0ca70d38480139
    .quad 0xf681cd88629932db
    .quad 0x956e446eb1d5e44c
    .quad 0xb61c46d55afea173
    .quad 0x5eb457539921392b
    .quad 0x8984a66524274af3
    .quad 0x28c36917aa41eba6
    .quad 0xcc6fe68af166b2f0
    .quad 0x3bce1b6ccd653297
    .quad 0x8ce1fb2341b1801b
    .quad 0xa6482b623f534f12
    .quad 0xdd14474ecc2244b6
    .quad 0xd1e6ca2bdd11e5e0
    .quad 0xcdc5fc1f124e4473
    .quad 0x144cf976fa0261c9
    .quad 0x901cd0be33d05a43
    .quad 0x7dfe6af16fdf4c09
    .quad 0xedde5c6ec3081c52
    .quad 0x09ce3364dc607dbb
    .quad 0x385682ce524bdf98
    .quad 0x13362e3cf14a269f
    .quad 0xfd77d4166dfd378c
    .quad 0x51be5a8c159b5024
    .quad 0xcf6bedcb2ea709e3
    .quad 0x7a45ab46f5f47d38
    .quad 0xf849c5023c596ec0
    .quad 0xbdc801425a978007
    .quad 0x977ab604d2ee2bb1
    .quad 0xfb18587b929f3539
    .quad 0x32f03c12f607d4c2
    .quad 0x4883abd4cfba735f
    .quad 0xfbdad8122ad1f4b4
    .quad 0xed135ffa73f2024c
    .quad 0xb8ca0638c5daab93
    .quad 0x1cc75fc8c0437814
    .quad 0xae6e9628fa79adad
    .quad 0x1a2b07fe07369a07
    .quad 0x88a27d9c40f69006
    .quad 0xc8e28f0f4e201499
    .quad 0xb81693cc1a725e5a
    .quad 0x48bd1f9ae5960dd6
    .quad 0xe7bcf92e33dbb563
    .quad 0xba5da90976798e12
    .quad 0xbd98c6ef3987beba
    .quad 0x6a58113a074b889f
    .quad 0x12f27052c76b3b01
    .quad 0x57008b95d65da3aa
    .quad 0x73afc6d07725e30a
    .quad 0x8f379d2d73a1bd1e
    .quad 0x3935ade3a3f64268
    .quad 0x46b4a6596eb2f834
    .quad 0x996e20d8612cd4cd
    .quad 0xd4d44a32f35e0eb6
    .quad 0x931cfd77164ea4a9
    .quad 0x66342fa4e16b4013
    .quad 0xea210d3ba96739fa
    .quad 0x19979531658843fb
    .quad 0x5d5efe901ab6fe8c
    .quad 0xd278dc59d84380d4
    .quad 0xe2931ef5c4622c9e
    .quad 0x59e20c685a6572dc
    .quad 0x7a044d91656f71e6
    .quad 0xeb1e02597ca9feb6
    .quad 0x34b6cb71ee985362
    .quad 0x37258b8ca4b92517
    .quad 0xcc4ccc82d2a62754
    .quad 0xce88ee9624189e42
    .quad 0x1daa75d134ffe548
    .quad 0xd289c408bc462635
    .quad 0x92d42cb0038d429c
    .quad 0xd8db7535fecb340f
    .quad 0xdbda2f8ab7fe55a6
    .quad 0x2f262926ea138451
    .quad 0xe720a61e7cab8f60
    .quad 0x40758a0f57ff95dd
    .quad 0x4f97ef44e0eeb981
    .quad 0xd280843e16e48363
    .quad 0xc6f3bab535c78220
    .quad 0xf676c541b2411940
    .quad 0xc469ab769f98ee11
    .quad 0x241434918c5c1062
    .quad 0xa8e1778bcfa94893
    .quad 0xf81e565040b411f1
    .quad 0x3d0ca1b0b623491a
    .quad 0x91bfa16b1882361e
    .quad 0x4c8e6960c7c477ee
    .quad 0x85e03367f631ddf0
    .quad 0x526a6ca86a9670c5
    .quad 0x9400ab6ed895585e
    .quad 0x5b4e3fa38e330871
    .quad 0x8618dbeb27b66dc5
    .quad 0x816727c6758e6791
    .quad 0xa42686e43a4f79c5
    .quad 0x351e0fc7501444a3
    .quad 0xde7f85638dcedd3d
    .quad 0x542813b1be5eb7e6
    .quad 0xe7f6857c20da6aba
    .quad 0x23383bbe8b076f0b
    .quad 0xf9367c50652e77f7
    .quad 0xd5c9b044b7f8fed1
    .quad 0xd04a6f7ad26bbbc4
    .quad 0xfabaaa1afe61f1a4
    .quad 0x4821346fda3c85c0
    .quad 0x0780aeec097a5104
    .quad 0xd4fc9871b6273043
    .quad 0x68215e5d08cb573a
    .quad 0xd8254ed0f296f11b
    .quad 0xd9e289175df13f8b
    .quad 0x806351bc0aeaa499
    .quad 0x9403031c7616f378
    .quad 0xaf6d07ecb992dfad
    .quad 0xa2f0a4ac74ab15c3
    .quad 0x4bc322398111f27f
    .quad 0x663df1618b3bf0a9
    .quad 0xad618e446775d49a
    .quad 0x549b38dfc02d0449
    .quad 0x7caaca0740d7b213
    .quad 0x0523d0b914748e86
    .quad 0xf97ddbb9f0c759b0
    .quad 0x264bff9dc877a792
    .quad 0x108eae3850e1829d
    .quad 0x5c249526a7ef21b8
    .quad 0x0f8160210dff80f8
    .quad 0x622c8d8ba31b2d41
    .quad 0xdecf4743526d7b24
    .quad 0x238f8c3c37452220
    .quad 0xe8ab33486db23109
    .quad 0xdedc49dd3bd48f75
    .quad 0x5736c9c2488b3126
    .quad 0x3993b03f013e5abe
    .quad 0x43d9bdfb36763f92
    .quad 0xf33891e2678b3ee4
    .quad 0x787069d24cfcb163
    .quad 0xf1f5159067cee390
    .quad 0xc752f2237cd4e3cd
    .quad 0x7753f6de981ebca8
    .quad 0x438f256ec6379ce3
    .quad 0x7762f9bf0453c09f
    .quad 0x7474bead72ce512e
    .quad 0x872197baed0b7f12
    .quad 0xbff68db66d0f50c2
    .quad 0x9f6a84aacb8b890b
    .quad 0x9892e7c637ce2585
    .quad 0xa2f188ee5db8fb0e
    .quad 0x2b89cb616ff8752d
    .quad 0x2ca01513f3204e36
    .quad 0x90fcb0c0a81ce244
    .quad 0x7507f463cf22eeee
    .quad 0x5a9da56d8d5f4343
    .quad 0x850d2c9d9f71ad1f
    .quad 0xe1bae5a005e4f136
    .quad 0xfbb49c723714dee7
    .quad 0x1c62d465bf53059c
    .quad 0xba1da18b5fa395e9
    .quad 0xa695e07b0a4fa773
    .quad 0x72dd3819b51f8b13
    .quad 0x53485c1310acda2b
    .quad 0x18d40eeaa0d3fde0
    .quad 0x84f9d5eb174f09ec
    .quad 0x5d8a1d26ec504ee4
    .quad 0xb39fe5533a8683b8
    .quad 0x552c69cc173425d5
    .quad 0x3e485f4a2106ea18
    .quad 0x3c0363fe59fdc463
    .quad 0x3ec415a3447bdb02
    .quad 0x640679b68270ee5e
    .quad 0x095c22c494b331a0
    .quad 0x429299b903b12639
    .quad 0xb9a7fdc6c360ef91
    .quad 0x7f9bc55947b084d1
    .quad 0x7c8504431dc6c69b
    .quad 0x69768d5dabcec502
    .quad 0x18c619cb47a3c491
    .quad 0x0fcca679d6926ed2
    .quad 0x580e804fe9d43421
    .quad 0x5e0c2d6f7ceb0ea6
    .quad 0xfa521c95896c8712
    .quad 0x43add97d99de4913
    .quad 0x6db1c6b33358bb84
    .quad 0x61fa5d28b9abae9c
    .quad 0xfa48cfff2b7d7d37
    .quad 0xc04a3ffc911628f5
    .quad 0xa67d0388fda083bb
    .quad 0x5e652210f222bd51
    .quad 0x8ff1eac611e0cc1e
    .quad 0x71ffbb2ad6ad3539
    .quad 0x784218a4482b92f3
    .quad 0xbe4ff402e476d8b8
    .quad 0x5e404e0cedee8995
    .quad 0x547cd2ec33b8e1e7
    .quad 0xd3eaec35627cc481
    .quad 0xd6795dbcc5c35ee1
    .quad 0x2b9e783a5e72efa0
    .quad 0x71fc771be252e0d0
    .quad 0x402ffd665cb6122e
    .quad 0xb89de74e8bb3a0be
    .quad 0x38ab5af920bada39
    .quad 0xdd10876abe78d527
    .quad 0x5515039c28d687f9
    .quad 0xb7380eb7aa3b008b
    .quad 0x1fcb9af00094b9f4
    .quad 0xe0223910238a9f06
    .quad 0x21a6cd95337a9c5a
    .quad 0x81a367628f3c1164
    .quad 0x61c146530cc739db
    .quad 0x23f1e0cac1f2368d
    .quad 0x56f509ed2129bcba
    .quad 0x76f5299e78f0b51d
    .quad 0x0407204a18934ee7
    .quad 0x2575847e638ec3b0
    .quad 0x1611ea1f610a444b
    .quad 0xe4eb5d16bf2ea210
    .quad 0xe3cd89539ab042c7
    .quad 0x15d7d78f2220a068
    .quad 0x429a555b82601dcc
    .quad 0x26b424784be7c3a6
    .quad 0xd244cde893338f54
    .quad 0xbd928eb5baefd4ec
    .quad 0xf94255c655741f1b
    .quad 0xaf9d9e91e35c05f4
    .quad 0x19be3bfbb62a20ae
    .quad 0x716e9988940f1a1f
    .quad 0x8255e1dc15ee8980
    .quad 0xf1b1ed34c434d33c
    .quad 0x03237076a69d6e3f
    .quad 0xf24ed00be9b7a693
    .quad 0x866952243173620a
    .quad 0x5c18e377c5865804
