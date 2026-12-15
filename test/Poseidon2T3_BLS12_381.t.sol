// SPDX-License-Identifier: MIT
pragma solidity >=0.8.8;

import {Test} from "forge-std/Test.sol";
import {Poseidon2T3_BLS12_381} from "../src/Poseidon2T3_BLS12_381.sol";

// Known-Answer-Tests (KATs) for the Poseidon2 permutation over BLS12-381, state size 3.
// The [0, 1, ..] vector is the one printed by the original Poseidon2 parameter generation script:
// https://github.com/TaceoLabs/eddsa-babyjubjub/blob/main/poseidon2/src/bls12_381/t3.rs
// The remaining vectors were computed with an independent reference implementation of the same parameters.
contract Poseidon2T3_BLS12_381_KAT_Test is Test {
    uint256 constant PRIME = 0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000001;

    function _check(uint256[3] memory input, uint256[3] memory expected) internal pure {
        uint256[3] memory got = Poseidon2T3_BLS12_381.permutation(input);
        assertEq(got[0], expected[0]);
        assertEq(got[1], expected[1]);
        assertEq(got[2], expected[2]);
    }

    function _checkCompress(uint256[3] memory input, uint256 expected) internal pure {
        assertEq(Poseidon2T3_BLS12_381.compress(input), expected);
    }

    function test_permutation_matches_kats() public pure {
        _check(
            [
                uint256(0x0000000000000000000000000000000000000000000000000000000000000000),
                0x0000000000000000000000000000000000000000000000000000000000000001,
                0x0000000000000000000000000000000000000000000000000000000000000002
            ],
            [
                0x1b152349b1950b6a8ca75ee4407b6e26ca5cca5650534e56ef3fd45761fbf5f0,
                0x4c5793c87d51bdc2c08a32108437dc0000bd0275868f09ebc5f36919af5b3891,
                0x1fc8ed171e67902ca49863159fe5ba6325318843d13976143b8125f08b50dc6b
            ]
        );
        _check(
            [
                uint256(0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000000),
                0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000000,
                0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000000
            ],
            [
                0x7152a530a21ae331808f58f1cb788b55b4fe96d76d2d09bfbe86e210901eb681,
                0x3397c0f744bc52cc01c68caeb33646368e061fd571d54926b33ea38413695b92,
                0x19d480131e31c787c971b555bf4d40d4d248448e40d9d46470234eea59a31048
            ]
        );
        _check(
            [
                uint256(0x0000000000000000000000000000000000000000000000000000000000000000),
                0x0000000000000000000000000000000000000000000000000000000000000000,
                0x0000000000000000000000000000000000000000000000000000000000000000
            ],
            [
                0x44fbea4934de59fe3dea4bb6ce5f053fe967f8c43a872b343a6d12fe40d75ca3,
                0x3adcbb4b9afbb07dc4ab2f472d56d0fd84218b13637dc79ae8ca9bc82fd3caa4,
                0x43bd99b4f7761171142eaae1d22bcfaeac77c9a6caa931e6c09996ab144ddf4b
            ]
        );
        _check(
            [
                uint256(0x455d266b90260ac9d4871e0d2710571bdb1e2d82508c8e3b870e81d114a9a8cc),
                0x076b23f2c1995be1c630dc5517d214282d8cb6a0054f84a65aa6c239ca5feb6d,
                0x5944d7898660c943e60f41cc5698c2dd179c7fdb4423439621f3ae8449338724
            ],
            [
                0x3cf64dd2a7085056f9df06a2dbbbcb79409fe12895de1ea39d667cd753bdc35c,
                0x734a9d4d7a81781629c8f3951f8fc83cf52822a636637b797e6d4d5718fdb112,
                0x43f2197ffbeb81bfd1e13e9096483e374961e6bc379c442942a44d97cf816625
            ]
        );
        _check(
            [
                uint256(0x2a3a2787f10e8159933de6648a5dad0adf043a5216550415f600c156cca98ca5),
                0x3417a4bc08b57d353eaa23726238e48ed6e4096d2646f1b8f37c6d1e7be29c0b,
                0x0288dbf37dc393cecc862c76291d0a3f0c493dee5d626c750be1f4482c8093c6
            ],
            [
                0x3679e690cc6090d09e844cf03784828c038bff9eed5f345436107ab5c905718e,
                0x1f9f5c4a2b7b7900d0aadb857837565b9011448d16bf15443437448aa94af4da,
                0x29819af4bcd8d20cda48c7166c89149957b2b7b6d67123389c6d329352a2131a
            ]
        );
        _check(
            [
                uint256(0x155df3de0f4e80ece7c6b0688ed490a65c12d71bc7cd94d4f4909f9958da1492),
                0x64e04e506b272d5b4e97ae2dcaa066521bddbcc5fd537308dd9618e21d30eb45,
                0x297d73ebb076abd464289af5c662e6df779a1ebb1405b8f5087474aa27eeb3aa
            ],
            [
                0x0eac50b6013b4e499f61a3f30fdb4cc8f3aa143408b82255fbde475f3f4e0bc2,
                0x0879e2ae89d9fa1c4fff7d832b7548dd3421b67ee1ee68df073dee1e717d3f32,
                0x590ed4f53267cf86480cd038e58219c9d9b0772172db700a44634364208a525a
            ]
        );
        _check(
            [
                uint256(0x2895fd9da7f703f91779c37d5e404ad408a87efddc8f82dcc03165282a4e746f),
                0x4165a29495640bb03f8f6c5b30d52f8e2d7912d3c1d82b1e10bc1e6ddc6036fa,
                0x23e85bfde66bb7a1f376a808a28cac110783f615238db5d7eb99204445906ff9
            ],
            [
                0x3a4146f1bbc2d7ebe3be4275a2bfbac4f0292f1ef776aa883c09caa731dfa82c,
                0x55ee37a4f03495f0d708845b5b0571b282419d7a2f0a7e4dc1ec887315040fd1,
                0x5780c8faadeee8d638149e8884efef7a1cd454ccf31a81cc78ecad46fd157576
            ]
        );
    }

    function test_compress_matches_kats() public pure {
        _checkCompress(
            [
                uint256(0x733a11a49a2071e402d222e4fd05adcd74a74c1e3c13e3654404d4c9c4b01d03),
                0x5d001f9dd9478818542e7f70a25145781fd3964c49519d29be392b2e73dc9419,
                0x1e9e057348496e50cea0c24cb09c3e17f8daef724f66701ef1466fbdfdd2d157
            ],
            0x153cf5321955427003c9e09274634d36979086b91ec380176ef2bbaea52f66bd
        );
        _checkCompress(
            [
                uint256(0x0d128fef193194a11863728011f0a2aa52eadec5d63e22f57cf1e4f89626a063),
                0x059e76d625eb6b6606cf979d6c39c1849524c8d2ab74cea781ced9d370cb9783,
                0x01066f6eeba9a961c1e8564b737110eebc611e9f9b306f74d0084949cc5fbb6a
            ],
            0x62a22211b57211fdb1ab87adf086636363e275d7a19fe6ce8b5a2ca44d199fb0
        );
        _checkCompress(
            [
                uint256(0x5252e82cd0f7c9e5b02cfc52302e809ac58f8a39c77d94f8f9057950998ea5d3),
                0x35ad5637186d808ce1c65bc7daf79b97e2d9dbe302d62b629373c7b566d04cb4,
                0x382cd898b6b028e7fbc7881a42a1cbaf971e377e3826ce760d2dbc2330607cd3
            ],
            0x39b440b684818b9ba4db6c3a943d13016562f0816d6d13d5123a5d23c97ffcc5
        );
        _checkCompress(
            [
                uint256(0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000000),
                0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000000,
                0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000000
            ],
            0x7152a530a21ae331808f58f1cb788b55b4fe96d76d2d09bfbe86e210901eb680
        );
    }

    function test_compress_reverts_when_input_not_in_field() public {
        vm.expectRevert(Poseidon2T3_BLS12_381.NotInPrimefield.selector);
        Poseidon2T3_BLS12_381.compress([PRIME, uint256(0), uint256(0)]);

        vm.expectRevert(Poseidon2T3_BLS12_381.NotInPrimefield.selector);
        Poseidon2T3_BLS12_381.compress([uint256(0), PRIME, uint256(0)]);

        vm.expectRevert(Poseidon2T3_BLS12_381.NotInPrimefield.selector);
        Poseidon2T3_BLS12_381.compress([uint256(0), uint256(0), PRIME]);

        // Boundary: PRIME - 1 is in-field and must not revert.
        Poseidon2T3_BLS12_381.compress([PRIME - 1, PRIME - 1, PRIME - 1]);
    }

    function test_permutation_reverts_when_input_not_in_field() public {
        vm.expectRevert(Poseidon2T3_BLS12_381.NotInPrimefield.selector);
        Poseidon2T3_BLS12_381.permutation([PRIME, uint256(0), uint256(0)]);

        vm.expectRevert(Poseidon2T3_BLS12_381.NotInPrimefield.selector);
        Poseidon2T3_BLS12_381.permutation([uint256(0), PRIME, uint256(0)]);

        vm.expectRevert(Poseidon2T3_BLS12_381.NotInPrimefield.selector);
        Poseidon2T3_BLS12_381.permutation([uint256(0), uint256(0), PRIME]);

        // Boundary: PRIME - 1 is in-field and must not revert.
        Poseidon2T3_BLS12_381.permutation([PRIME - 1, PRIME - 1, PRIME - 1]);
    }

    function test_unchecked_variants_match_kats() public pure {
        uint256[3] memory input1 = [
            uint256(0x733a11a49a2071e402d222e4fd05adcd74a74c1e3c13e3654404d4c9c4b01d03),
            0x5d001f9dd9478818542e7f70a25145781fd3964c49519d29be392b2e73dc9419,
            0x1e9e057348496e50cea0c24cb09c3e17f8daef724f66701ef1466fbdfdd2d157
        ];
        assertEq(
            Poseidon2T3_BLS12_381.compressUnchecked(input1),
            0x153cf5321955427003c9e09274634d36979086b91ec380176ef2bbaea52f66bd
        );

        uint256[3] memory permInput = [uint256(0), 1, 2];
        uint256[3] memory permGot = Poseidon2T3_BLS12_381.permutationUnchecked(permInput);
        assertEq(permGot[0], 0x1b152349b1950b6a8ca75ee4407b6e26ca5cca5650534e56ef3fd45761fbf5f0);
        assertEq(permGot[1], 0x4c5793c87d51bdc2c08a32108437dc0000bd0275868f09ebc5f36919af5b3891);
        assertEq(permGot[2], 0x1fc8ed171e67902ca49863159fe5ba6325318843d13976143b8125f08b50dc6b);
    }
}
