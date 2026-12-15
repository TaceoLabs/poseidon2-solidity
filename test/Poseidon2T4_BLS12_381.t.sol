// SPDX-License-Identifier: MIT
pragma solidity >=0.8.8;

import {Test} from "forge-std/Test.sol";
import {Poseidon2T4_BLS12_381} from "../src/Poseidon2T4_BLS12_381.sol";

// Known-Answer-Tests (KATs) for the Poseidon2 permutation over BLS12-381, state size 4.
// The [0, 1, ..] vector is the one printed by the original Poseidon2 parameter generation script:
// https://github.com/TaceoLabs/eddsa-babyjubjub/blob/main/poseidon2/src/bls12_381/t4.rs
// The remaining vectors were computed with an independent reference implementation of the same parameters.
contract Poseidon2T4_BLS12_381_KAT_Test is Test {
    uint256 constant PRIME = 0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000001;

    function _check(uint256[4] memory input, uint256[4] memory expected) internal pure {
        uint256[4] memory got = Poseidon2T4_BLS12_381.permutation(input);
        assertEq(got[0], expected[0]);
        assertEq(got[1], expected[1]);
        assertEq(got[2], expected[2]);
        assertEq(got[3], expected[3]);
    }

    function _checkCompress(uint256[4] memory input, uint256 expected) internal pure {
        assertEq(Poseidon2T4_BLS12_381.compress(input), expected);
    }

    function test_permutation_matches_kats() public pure {
        _check(
            [
                uint256(0x0000000000000000000000000000000000000000000000000000000000000000),
                0x0000000000000000000000000000000000000000000000000000000000000001,
                0x0000000000000000000000000000000000000000000000000000000000000002,
                0x0000000000000000000000000000000000000000000000000000000000000003
            ],
            [
                0x28ff6c4edf9768c08ae26290487e93449cc8bc155fc2fad92a344adceb3ada6d,
                0x0e56f2b6fad25075aa93560185b70e2b180ed7e269159c507c288b6747a0db2d,
                0x6d8196f28da6006bb89b3df94600acdc03d0ba7c2b0f3f4409a54c1db6bf30d0,
                0x07cfb49540ee456cce38b8a7d1a930a57ffc6660737f6589ef184c5e15334e36
            ]
        );
        _check(
            [
                uint256(0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000000),
                0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000000,
                0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000000,
                0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000000
            ],
            [
                0x193809ebcee106ba3df17476f7cbc937c87cc81b755e558dc2a92fbd0785b6d9,
                0x4748d1a0282c15da39eac17c39b6242382a948a107c81e65c497ff5cc9328b24,
                0x5c694212df3fab67ed51b66eeffc710657d94599c57ea512c34c201605109b4f,
                0x31f37d98e5da0c892a44ed3bf107acc42833e4790283acccb6a5a5788bfb81d9
            ]
        );
        _check(
            [
                uint256(0x0000000000000000000000000000000000000000000000000000000000000000),
                0x0000000000000000000000000000000000000000000000000000000000000000,
                0x0000000000000000000000000000000000000000000000000000000000000000,
                0x0000000000000000000000000000000000000000000000000000000000000000
            ],
            [
                0x447e7f6236dfaf8f3ddf7f0cd38eae309b9bff95f4ea6ecf2a46d106abd0623c,
                0x4c4067bb85ab1eb11d9be103fab512a0129956d80068186abef1adb6593dd8f7,
                0x35dd7a59bf784d50cda21875161f7cd77133eb9bb44949e9bc5b17cd4d0f2b5c,
                0x5ebc148928e0a8abfeb7f4717c3cdc7d7d79daf08565569ccef3a845498634a4
            ]
        );
        _check(
            [
                uint256(0x54907af4f50a202fec550559a516f46dea479ff36e0a49541fe61526613d6d0c),
                0x6822e8d49b53af980c7f760637814a0780e472499ce8166a1381b3077432971d,
                0x6f99f2db952299e650dd16c614715aa4e485d13420f6e75e11a0ea2d3a1c81c5,
                0x6185d0de57d2ab7200cedf07fa661a58752215727fa671eb2dbcae4447bc4d94
            ],
            [
                0x37fa598e18c03cfe701b43e2fd4f4c104bac8310cf045b8359a5082b9f689113,
                0x5ff51d7723964b5fea981047edfdc817ee3c34be4dfab61d9325ac727aeadfdc,
                0x5ddddab5f144b525b0759a4959fe6a4f91233cabc0a90a05bc008b3db4b3b7ab,
                0x586373680ecc484854a6a318616ced622cfcb1cf245de81c96abd9b4ff8f4edf
            ]
        );
        _check(
            [
                uint256(0x4ccf35f8419fefcea9547c3c5fc256398bcb3766263362aa417832c15b4829d5),
                0x35fc043bb102012fc08fd46d317649b54a8c125c49cea714e08a75ca1d36e3a7,
                0x720cbb957db996f168f3f61e335da7e9b93a876d9d650aa5f8b0b016a5c140d8,
                0x10899e7fc7e654cf08a93d531e922a60e03690bf224f402bf35c9f6f9824a8d9
            ],
            [
                0x121f75664a2ca88392176e289d94d951b1451f24fe67186b462886be39af6787,
                0x30a83a92b98bba1302b09df1678fb58ddbce10d9b238439bc8dbc0c7a6b84601,
                0x61c7a17f3c1c126a75612a0c95f46f77509eb2aab2862473a3634afa7efb73fb,
                0x5c25402f57c076ae7838a541071b1939ceed64580fedafbe81a340e2d9f88808
            ]
        );
        _check(
            [
                uint256(0x0e4b9da81799ee58bbd5622172340c552d8f83a406b6f569558780c8cab21e1f),
                0x09c36ec1e723547852e1dc3694957112ded0ff62d9fbd053daf8beb7be84695f,
                0x40740f5cfbd07f6e2816dc313511c454590567be459ec58a4f0c65879f325b8a,
                0x0f7f569ad2c80deca4542217be98fd30b9a8ec4631e07b48639f89de2a9ec56d
            ],
            [
                0x70b0c5f3f6b4eb98b294cfaabb735ddb737509ed84200f175c87a9a422a7e277,
                0x44843aaa08b0dc2f8c6b91219f969a85d4c7c1ebdd450d1f6730855e5b1ee8f4,
                0x2fd48811172959fa65f792165d7b8be5715b89f3558314d2292e624acd5093b8,
                0x2ab94eeade50d396cb40e0a07bfb3c06a8762bb089af101c050498000cefce61
            ]
        );
        _check(
            [
                uint256(0x0a047630e1a6b32988593ddd4cb5baeb3dedbeeb02acb5d9f6c74fecd614052f),
                0x04eee3ddbbe9c4f594545fea2602119f915f2bf4891cb69376a5c78acf0b60c3,
                0x19314aeb72bfe005ee620f0cd3354eb811083d5c81631643ad199819d28c46f8,
                0x5e3f4bf2c98f9ee4e589347434727d2869676c31babe90ab9f6b34679c3a8fb6
            ],
            [
                0x547ae759a6c448c8f630d77136adab544e4d0f5e74cf0c47243e4db539d0ae1c,
                0x127327544b6ecaed3487ceab75301818e382043eb73a5d6e097fdbc668788052,
                0x65754c75e99d571b07f9eedd4a7b933957f25dfb1ea7771740c27249ec313055,
                0x0c82169d711947f99c15a0e00995972cab5018370cdd7260bad80073005e6518
            ]
        );
    }

    function test_compress_matches_kats() public pure {
        _checkCompress(
            [
                uint256(0x46f88847f144e7bf4ce8d1fc6caebe4d8bbaa00f68b5765e8ed94bcd6ee82fe5),
                0x59e35197bab009e36f5cd3db1aa965288a7c0cbb0e562be224f640e9c76652b0,
                0x49790669e207653a55ffdb6031474623d24e696483c5b438b543d4c492bdcab3,
                0x1ab983205cf89f0b9f97fcb7fbd729b0a344c333a814487af72ed8a75fa9c23e
            ],
            0x120b20c9095f17b192668fcf029405f59153e31863ebab0750337599f4ec732a
        );
        _checkCompress(
            [
                uint256(0x450d20cadba73a9b5424f5b44dd78a6a649201af1640112025a13c2260af959e),
                0x06ffa431f491bd91f51bcd6de883f82daa4fd739ca0c481590cf99160d2fee21,
                0x6b09b2319dfae8d47cb503de1380210bcee187148eaeac909dd7dd48ccb2f843,
                0x43f31c51f5b5b1678f1e0e4ad5b595bd6b8755c416590621e1ffd39dc9b97203
            ],
            0x47ae9f1ac2b03b3cdcc76b0e0dc8c1a3d282c22288e3daa690896002ec828e11
        );
        _checkCompress(
            [
                uint256(0x022f9fc8e3f976da5bf4066d97729ee26e82496ea762f9fc40746de4d1f5a218),
                0x20315bbdd7ac209022998be82f685fff16af1fb4e4df9e60bc66e82dfebc8b3c,
                0x30ba1c89c288224d8a0ab37d5f1f8c896e90f88457aadbc8ff110efaa45f3b9a,
                0x2dbb2eb1797763d408f9bc7044928daebe2ebd79cd04744227fd99f6af03cae0
            ],
            0x122d5296a7b83ebdb71e38558fec6cbe66d3fe07a4c697124554bf40347d8533
        );
        _checkCompress(
            [
                uint256(0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000000),
                0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000000,
                0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000000,
                0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000000
            ],
            0x193809ebcee106ba3df17476f7cbc937c87cc81b755e558dc2a92fbd0785b6d8
        );
    }

    function test_compress_reverts_when_input_not_in_field() public {
        vm.expectRevert(Poseidon2T4_BLS12_381.NotInPrimefield.selector);
        Poseidon2T4_BLS12_381.compress([PRIME, uint256(0), uint256(0), uint256(0)]);

        vm.expectRevert(Poseidon2T4_BLS12_381.NotInPrimefield.selector);
        Poseidon2T4_BLS12_381.compress([uint256(0), PRIME, uint256(0), uint256(0)]);

        vm.expectRevert(Poseidon2T4_BLS12_381.NotInPrimefield.selector);
        Poseidon2T4_BLS12_381.compress([uint256(0), uint256(0), PRIME, uint256(0)]);

        vm.expectRevert(Poseidon2T4_BLS12_381.NotInPrimefield.selector);
        Poseidon2T4_BLS12_381.compress([uint256(0), uint256(0), uint256(0), PRIME]);

        // Boundary: PRIME - 1 is in-field and must not revert.
        Poseidon2T4_BLS12_381.compress([PRIME - 1, PRIME - 1, PRIME - 1, PRIME - 1]);
    }

    function test_permutation_reverts_when_input_not_in_field() public {
        vm.expectRevert(Poseidon2T4_BLS12_381.NotInPrimefield.selector);
        Poseidon2T4_BLS12_381.permutation([PRIME, uint256(0), uint256(0), uint256(0)]);

        vm.expectRevert(Poseidon2T4_BLS12_381.NotInPrimefield.selector);
        Poseidon2T4_BLS12_381.permutation([uint256(0), PRIME, uint256(0), uint256(0)]);

        vm.expectRevert(Poseidon2T4_BLS12_381.NotInPrimefield.selector);
        Poseidon2T4_BLS12_381.permutation([uint256(0), uint256(0), PRIME, uint256(0)]);

        vm.expectRevert(Poseidon2T4_BLS12_381.NotInPrimefield.selector);
        Poseidon2T4_BLS12_381.permutation([uint256(0), uint256(0), uint256(0), PRIME]);

        // Boundary: PRIME - 1 is in-field and must not revert.
        Poseidon2T4_BLS12_381.permutation([PRIME - 1, PRIME - 1, PRIME - 1, PRIME - 1]);
    }

    function test_unchecked_variants_match_kats() public pure {
        uint256[4] memory input1 = [
            uint256(0x46f88847f144e7bf4ce8d1fc6caebe4d8bbaa00f68b5765e8ed94bcd6ee82fe5),
            0x59e35197bab009e36f5cd3db1aa965288a7c0cbb0e562be224f640e9c76652b0,
            0x49790669e207653a55ffdb6031474623d24e696483c5b438b543d4c492bdcab3,
            0x1ab983205cf89f0b9f97fcb7fbd729b0a344c333a814487af72ed8a75fa9c23e
        ];
        assertEq(
            Poseidon2T4_BLS12_381.compressUnchecked(input1),
            0x120b20c9095f17b192668fcf029405f59153e31863ebab0750337599f4ec732a
        );

        uint256[4] memory permInput = [uint256(0), 1, 2, 3];
        uint256[4] memory permGot = Poseidon2T4_BLS12_381.permutationUnchecked(permInput);
        assertEq(permGot[0], 0x28ff6c4edf9768c08ae26290487e93449cc8bc155fc2fad92a344adceb3ada6d);
        assertEq(permGot[1], 0x0e56f2b6fad25075aa93560185b70e2b180ed7e269159c507c288b6747a0db2d);
        assertEq(permGot[2], 0x6d8196f28da6006bb89b3df94600acdc03d0ba7c2b0f3f4409a54c1db6bf30d0);
        assertEq(permGot[3], 0x07cfb49540ee456cce38b8a7d1a930a57ffc6660737f6589ef184c5e15334e36);
    }
}
