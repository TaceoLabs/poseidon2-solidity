// SPDX-License-Identifier: MIT
pragma solidity >=0.8.8;

import {Test} from "forge-std/Test.sol";
import {Poseidon2T2_BLS12_381} from "../src/Poseidon2T2_BLS12_381.sol";

// Known-Answer-Tests (KATs) for the Poseidon2 permutation over BLS12-381, state size 2.
// The [0, 1, ..] vector is the one printed by the original Poseidon2 parameter generation script:
// https://github.com/TaceoLabs/eddsa-babyjubjub/blob/main/poseidon2/src/bls12_381/t2.rs
// The remaining vectors were computed with an independent reference implementation of the same parameters.
contract Poseidon2T2_BLS12_381_KAT_Test is Test {
    uint256 constant PRIME = 0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000001;

    function _check(uint256[2] memory input, uint256[2] memory expected) internal pure {
        uint256[2] memory got = Poseidon2T2_BLS12_381.permutation(input);
        assertEq(got[0], expected[0]);
        assertEq(got[1], expected[1]);
    }

    function _checkCompress(uint256[2] memory input, uint256 expected) internal pure {
        assertEq(Poseidon2T2_BLS12_381.compress(input), expected);
    }

    function test_permutation_matches_kats() public pure {
        _check(
            [
                uint256(0x0000000000000000000000000000000000000000000000000000000000000000),
                0x0000000000000000000000000000000000000000000000000000000000000001
            ],
            [
                0x73c46dd530e248a87b61d19e67fa1b4ed30fc3d09f16531fe189fb945a15ce4e,
                0x1f0e305ee21c9366d5793b80251405032a3fee32b9dd0b5f4578262891b043b4
            ]
        );
        _check(
            [
                uint256(0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000000),
                0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000000
            ],
            [
                0x35f4bb260538c12cf747e1b0487404274efc0906b17deb6a7ce7bafb73d3a799,
                0x062452b925292afc9f2d5171c1f3834e1614c5e50963b9bb7efa77e2e468a69b
            ]
        );
        _check(
            [
                uint256(0x0000000000000000000000000000000000000000000000000000000000000000),
                0x0000000000000000000000000000000000000000000000000000000000000000
            ],
            [
                0x320736795f80cc1bce9c1dd59b814b4c6d5ff4d34c0d8e09430bdc2c32d991a1,
                0x62a26d8ed61577771462a660837470cc063a4651226eee07291b7b0024b47e9c
            ]
        );
        _check(
            [
                uint256(0x0d8b7f00e437aa9f33f86bd107152582938102b0f939478178a894fd7ab96edc),
                0x4e74781996ccb4439e8e86f287921216e1b178a1368ba488a7a09a6548a19825
            ],
            [
                0x35083a9c0a85879db0fa139eb1527aa329c650d46e574f1bf635e9349dda7075,
                0x0f23e6e8dedd8c5ab78aba8ed9cd573cf215bbbe33d44cc4a6b5888930ea609f
            ]
        );
        _check(
            [
                uint256(0x1c2a8fdca461f444637194ad3bfdf0b3a16c560044d4b90d9b5178fef3934f6e),
                0x69043f3ce5b0c00d3613621077284088d7191f50f22d78f7dd6342cdd0988d76
            ],
            [
                0x706261cf550844539e97f29d59bfd702b1a764ace3b548741b7b1043d37e2d9b,
                0x2136dbf14c0d0c817c3e591eb5463075c667f549332387bd22ffae9e57c4b6b8
            ]
        );
        _check(
            [
                uint256(0x72c7b1f997a816b22bfcb869b588a95b6b5651da9a2dcf6703e12b9b04ea4b7a),
                0x3355650e20f7c24cb53336746f56cba656a91e15ca23703d02d85127cba9ea18
            ],
            [
                0x479e59c2718b1f073c1218909f602a8fc694ec8895190564182612b8d290af83,
                0x4d6f2558a816657e8cd6f94b15f00856e0191acb1045fda2922bde7d29e8dbc7
            ]
        );
        _check(
            [
                uint256(0x56c0a23adfe6e636a56d854b61296b7d66fee7998bc7f3c0763ca79475a3126e),
                0x54dbd4c363c96444de1ee9a031062b3cda0b3b3f8a073b970cbe7115b96f9f87
            ],
            [
                0x73871a260b8524bc1146c12a3d8980472047e44cf77a1f5a2d383d8c341433fa,
                0x6ff7780836856b5b6d61a53a241d5ca0cd6a3a4ebc2a3e2583ebc8eb85762b16
            ]
        );
    }

    function test_compress_matches_kats() public pure {
        _checkCompress(
            [
                uint256(0x28241b5c45a821ef804d126581c516b2e1533d844286fac3247a50010d073684),
                0x4e22cd7e759a875a451d72e3b73926afd50f6a93ae44adcb1242e762775a49ef
            ],
            0x72b45bd977572e0c31bde452e306e451cf67a99aecadb5433fb8ff4f627aa9ea
        );
        _checkCompress(
            [
                uint256(0x3b97e8c5fd9dfc1bb67666327f453ed561105a388a870790a715d27318cfeb6f),
                0x59c8c6bf4ba71280bd9072045986c13991bc4cdec589752556421284f6b04ab8
            ],
            0x3bf1a3796c82f0407eea4c2f8d94c7bd013c1c73aeb45191e1922032302e2667
        );
        _checkCompress(
            [
                uint256(0x0f02bc86cfa0af9f0df2adff2b78ec7bf9ab0e72b15366a6d8f5040fa51a425e),
                0x6fe2a3dafb63a67adbe8603b5c3e3844b07d626aab2c072970f21a8cf22baa14
            ],
            0x47c41e179b8426d77479eb1559f6ec11beabc8c6c6763ce6898f64fcfc10b621
        );
        _checkCompress(
            [
                uint256(0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000000),
                0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000000
            ],
            0x35f4bb260538c12cf747e1b0487404274efc0906b17deb6a7ce7bafb73d3a798
        );
    }

    function test_compress_reverts_when_input_not_in_field() public {
        vm.expectRevert(Poseidon2T2_BLS12_381.NotInPrimefield.selector);
        Poseidon2T2_BLS12_381.compress([PRIME, uint256(0)]);

        vm.expectRevert(Poseidon2T2_BLS12_381.NotInPrimefield.selector);
        Poseidon2T2_BLS12_381.compress([uint256(0), PRIME]);

        // Boundary: PRIME - 1 is in-field and must not revert.
        Poseidon2T2_BLS12_381.compress([PRIME - 1, PRIME - 1]);
    }

    function test_permutation_reverts_when_input_not_in_field() public {
        vm.expectRevert(Poseidon2T2_BLS12_381.NotInPrimefield.selector);
        Poseidon2T2_BLS12_381.permutation([PRIME, uint256(0)]);

        vm.expectRevert(Poseidon2T2_BLS12_381.NotInPrimefield.selector);
        Poseidon2T2_BLS12_381.permutation([uint256(0), PRIME]);

        // Boundary: PRIME - 1 is in-field and must not revert.
        Poseidon2T2_BLS12_381.permutation([PRIME - 1, PRIME - 1]);
    }

    function test_unchecked_variants_match_kats() public pure {
        uint256[2] memory input1 = [
            uint256(0x28241b5c45a821ef804d126581c516b2e1533d844286fac3247a50010d073684),
            0x4e22cd7e759a875a451d72e3b73926afd50f6a93ae44adcb1242e762775a49ef
        ];
        assertEq(
            Poseidon2T2_BLS12_381.compressUnchecked(input1),
            0x72b45bd977572e0c31bde452e306e451cf67a99aecadb5433fb8ff4f627aa9ea
        );

        uint256[2] memory permInput = [uint256(0), 1];
        uint256[2] memory permGot = Poseidon2T2_BLS12_381.permutationUnchecked(permInput);
        assertEq(permGot[0], 0x73c46dd530e248a87b61d19e67fa1b4ed30fc3d09f16531fe189fb945a15ce4e);
        assertEq(permGot[1], 0x1f0e305ee21c9366d5793b80251405032a3fee32b9dd0b5f4578262891b043b4);
    }
}
