// SPDX-License-Identifier: MIT

pragma solidity >=0.8.8;

/// @title Poseidon2 hash function over the BLS12-381 scalar field, state size 2.
/// @dev Parameters are generated with the original Poseidon2 parameter generation script
/// (https://github.com/HorizenLabs/poseidon2/blob/main/poseidon2_rust_params.sage) and match
/// https://github.com/TaceoLabs/eddsa-babyjubjub/tree/main/poseidon2/src/bls12_381.
library Poseidon2T2_BLS12_381 {
    uint256 constant PRIME = 0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000001;

    /// @notice Provided input is not in the BLS12-381 scalar field.
    error NotInPrimefield();

    /// @notice Poseidon2 compression function.
    /// @dev Runs the permutation, then feeds the original first input forward into the
    /// result. Reverts with {NotInPrimefield} if any input is >= the BLS12-381 scalar field prime.
    /// @param inputs The two-element input state to compress.
    /// @return The compressed output, reduced modulo the BLS12-381 scalar field prime.
    function compress(uint256[2] calldata inputs) external pure returns (uint256) {
        if (inputs[0] >= PRIME || inputs[1] >= PRIME) revert NotInPrimefield();
        return _compress(inputs);
    }

    /// @notice {compress} without the prime-field input check.
    /// @dev Caller MUST ensure every input is already reduced modulo the BLS12-381 scalar
    /// field prime; unreduced inputs yield an undefined (non-canonical) result.
    /// @param inputs The two-element input state to compress.
    /// @return The compressed output, reduced modulo the BLS12-381 scalar field prime.
    function compressUnchecked(uint256[2] calldata inputs) external pure returns (uint256) {
        return _compress(inputs);
    }

    function _compress(uint256[2] calldata inputs) internal pure returns (uint256) {
        (uint256 r0,) = _perm(inputs[0], inputs[1]);
        // feed forward
        return addmod(r0, inputs[0], PRIME);
    }

    /// @notice Inline compression overload for Solidity consumers.
    /// @dev Unlike the external array overload, an internal library call embeds the
    /// permutation in the consumer. Reverts if any input is outside the field.
    function compress(uint256 s0, uint256 s1) internal pure returns (uint256) {
        if (s0 >= PRIME || s1 >= PRIME) revert NotInPrimefield();
        return compressUnchecked(s0, s1);
    }

    /// @notice Inline compression without field checks.
    /// @dev Every input MUST be less than {PRIME}.
    function compressUnchecked(uint256 s0, uint256 s1) internal pure returns (uint256) {
        (uint256 r0,) = _perm(s0, s1);
        return addmod(r0, s0, PRIME);
    }

    /// @notice Raw Poseidon2 permutation over the full BLS12-381 state.
    /// @dev Shares the exact round logic used by compress(), without the feed-forward
    /// addition on return. Reverts with {NotInPrimefield} if any element is >= the BLS12-381
    /// scalar field prime.
    /// @param state The two-element state to permute.
    /// @return The permuted state.
    function permutation(uint256[2] memory state) external pure returns (uint256[2] memory) {
        if (state[0] >= PRIME || state[1] >= PRIME) revert NotInPrimefield();
        return permutationUnchecked(state[0], state[1]);
    }

    /// @notice {permutation} without the prime-field input check.
    /// @dev Caller MUST ensure every element is already reduced modulo the BLS12-381 scalar
    /// field prime; unreduced inputs yield an undefined (non-canonical) result.
    /// @param state The two-element state to permute.
    /// @return The permuted state.
    function permutationUnchecked(uint256[2] memory state) external pure returns (uint256[2] memory) {
        return permutationUnchecked(state[0], state[1]);
    }

    /// @notice Inline permutation overload for Solidity consumers.
    function permutation(uint256 s0, uint256 s1) internal pure returns (uint256[2] memory) {
        if (s0 >= PRIME || s1 >= PRIME) revert NotInPrimefield();
        return permutationUnchecked(s0, s1);
    }

    /// @notice Inline permutation without field checks.
    /// @dev Every input MUST be less than {PRIME}.
    function permutationUnchecked(uint256 s0, uint256 s1) internal pure returns (uint256[2] memory state) {
        (state[0], state[1]) = _perm(s0, s1);
    }

    /// @dev The BLS12-381 scalar field prime is ~0.45 * 2^256, so 2 * PRIME < 2^256 < 3 * PRIME.
    /// Unlike the BN254 libraries there is no room for lazy reduction across rounds: every
    /// linear layer reduces its outputs with addmod/mulmod, so each state element is < PRIME
    /// at every round boundary. The only plain Yul `add`s sum two values that are each
    /// < PRIME (a round constant onto a state element, or two state elements), so they stay
    /// below 2 * PRIME and cannot wrap. mulmod/addmod accept any 256-bit operand. Any change
    /// to the reduction points must re-establish this bound.
    /// Precondition: every input must already be < PRIME; the bound above depends on it.
    function _perm(uint256 s0, uint256 s1) private pure returns (uint256 r0, uint256 r1) {
        assembly {
            let p := 0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000001
            function pow5(x, q) -> y {
                let x2 := mulmod(x, x, q)
                y := mulmod(mulmod(x2, x2, q), x, q)
            }
            {
                // external linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(s1, sum, p)
            }
            s0 := pow5(add(s0, 0x6267f5556c88257324c1c8b00d5871b2eba13cc39d72aa10dde6b69bc44c41c7), p)
            s1 := pow5(add(s1, 0x30347723511438a085118166c68bf0c4f4ab5c10a2c55adb5cf87cc9e030f60f), p)
            {
                // external linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(s1, sum, p)
            }
            s0 := pow5(add(s0, 0x10db856965e40038eb6427303181e7b7439f1a051aa4630c26cf86d0a0451a4b), p)
            s1 := pow5(add(s1, 0x5a3d2dcd541e4faaae7eb143eec847a0f652b6dc1b92e3f39ec23c808b3a5d63), p)
            {
                // external linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(s1, sum, p)
            }
            s0 := pow5(add(s0, 0x3b07f0ff7edcf93b1dd0487bc9fab1c6905f9ceee38dcce83efeb3a320398526), p)
            s1 := pow5(add(s1, 0x40c73c524b9fd0fab63128175befe07b5c63ccdde9ca10e1a37205c9607fdf8a), p)
            {
                // external linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(s1, sum, p)
            }
            s0 := pow5(add(s0, 0x3a933861cf23752376d94dbb24b0f3c61630787928875c07672b68abfb9191e0), p)
            s1 := pow5(add(s1, 0x71cc165e208570b2d5ef81db84e3c5e714ea4edfb36fc7fb11ef65a64b2d9755), p)
            {
                // external linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(s1, sum, p)
            }
            s0 := pow5(add(s0, 0x6c0dc9eb332b5d968bec8ad68fe24ce34087ea54093f153618434475bce402f8), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x0af5bafd335dae5c86967b11d5dcefb986a54c9d60d35eb06dc7a3fd779b3906), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x6e12847918f030f2626c150ab69e4be0f13d202ae1f8bc87ea74323e93372e3b), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x5565d40e21d059a26db241ca125d9316283eadf144b1318e604e253eeae1fe9a), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x608e01b42d3dca09fed9b54eadaaba3e4ce6aefe92b0dc954a0fa4683a9678f2), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x16bbe434b24f94e2c40ed1f4f9bd7d17e5be96c3aec15579b35fd80f0f80de9e), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x0d1be811a8e73220cab01ce981d475522c3d7dd9e2716c3a2cf4ddd541546890), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x5997a3affb18f942868b86f8ee10a68966e90bac7bbd8c65ede7e6e5ef1f6320), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x4d92e86d270041061eec80278079fca771499dea5ccdc99682a953bb3a038b8e), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x616c8c5ce232b9314f694fc6a968446ea9daf7a4079ce1a75fcc950741d680bb), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x677e31e7846d9131bdc350eaf11a8ff918dd258ddd800444424afab34dfdfe3d), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x4e7d7f85aefc110b233525ee3e53851aee7d3241e2a132585e0e25005eee0b0e), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x06a8b4539488b7dddc48c3a226dbda313f906e106f844196d55013d321244f13), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x5091517b6a85783108999f8e6bda3c793bef3f2e9589641d260bdfde8bdef00d), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x0d2703e5b30f54d7f414e901802d54f8c14cd6355415df6e0f063d16bef9c43a), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x56f69096811148eb38eec143d32565c077b3d1a4a4351f2b458f43b1659d4495), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x622d94d38d1ded428afd062008c5709b43a678f6ba518ec56383e8ffba473504), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x2730c607bba7333723a4a44577819b7db82a24574f6d13eee4c856c1ca3de9c7), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x01ac5f59256c5004dc1043c53b23800a3fbab53eb1a83f551056f227b514b9f6), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x0790b92523c973f1c95b94937afbb5796d89481e7a56328b44bab5ba81ae42f3), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x1d63b59d97bc269d13964fb3e8771d0acc749bc83eb2f0372484e266142bb8c0), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x1a52d04e5f14a3a05f7a01262df9e68c77fdf7e2bfb56c8b252d2140efdf0914), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x5aa9b3b808812b284857e8622843a8717fa5cb49b217017f31d79e8d0f963fc0), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x6a3d18fdbeb1d77ec1304539b00e6188786dbbc4435269b4c6281367f42656e3), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x4743e860df269a85dd76fb99dbe9d840eb669dc859754b3f74805e57ba288b00), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x6c32cac3946825f80a434c5ab397fc1a1c6a9bdfaab53175d4cf3d29ddb6cbc6), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x333b0eea5da7ed1e3959d16280a361aa77dd24ecbfb28e1b2583ac4e9894305c), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x3b503fc333b795ccc0c5bb3ae26b077dc3742cb745ec8821648c5ce7ebd9df18), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x4fa5853188d9f728a17532d94bee6fb28fee510380a5d50927c6c5b1ce283444), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x5d2ed8a6603a905bac490ebfb9e6c18f0bc9da1bbc2173291b18de6b6186118f), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x2d830a53584c5556264852f075c78f7f9eb068016ae88af9cda933d6ae52eca7), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x0250f4d6780ad29ae60e55f135b9ac80ccc7c81e3add37db276c26f1a2b1b86e), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x6e3e9595f59220599e23e830728d4a0c4d62515ec1ed10b72446cf4df5b4c308), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x2cd3314555d6faf23ee90cdb884f1c4697ebe98e3a450a624c4d896233b93cd5), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x584a408d0f370543b8413fee70a060a394e561f504d8679f7bece4bf222e4108), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x499cd53437b9fcbf7479c00fcc21295759074ce9bd1bb1fbd3460237aef4759e), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x56a9b567bd0646effd0608d74d537991136098d9a06af6cb3ff8f010efb57578), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x6a5fae2b00d968b931441b374e27ba4d03b306bd602d48731677169e75a67e8c), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x2e1cc28e390e64aa1d60edb99c0aeda7c8c32bdb01ba11abbad5026b46eccb27), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x2d4820000675df7c276beac408fe2e851e734a7008ae09bbcb3c96c70024f71b), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x0c2fe101a2b52b538b902c6b2dc992cb266f7636e05b0c068385b5fa19e97142), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x209b790b78c0e7927c6a178ef2f00b8687fc7bd4f21a9e02578551535002bc95), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x2dd0926cf56bbaaec6491513d08a9983f94a910852a7b4ea4bd4222b93e14c10), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x4316b39dd7d65b1bb575198104d409b169236a7ade371f7ab176fcbae75a5f0d), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x540276d61041b91f6ea3068ec260a9338b6e3da15d934e648c24f35aee04e535), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x37af612900b839977b146324c84772c58a4ccc0f6494cc054571827e74bfd2d3), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x2af00c93d59ed14c9911e5cb3781d772371e83228e4267bbce11d065c1955338), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x62b48779b0cf7ff2c10fd9b91a6ff7b7a99f935e961a5a94aa38f9d4f71c8b4c), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x540bf5bbe01f28563bcbe11a2ce346d8231a2cdd0fe07641f9fa89e5c21978e3), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x232b6c847a6d23912cb10ecbe50b53491f67f71e9b87a4a30446f2218017874b), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x0ab34adbe77b8f1e57a370e4fd626071eea74b3f0b66644a629efaa0e96456c0), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x1a83e43ef118c90046b1bdbeab8dd5cdcab632807c2cd0dc9147cbc5b7084be8), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x1ec6fa41b41b672d9005468720918130b642567462a3d557a595d4dc6c56f2f9), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x01f81a153199a751a111b8f5212cfc5bf82aacf0287d03e1864f8e5713fe4a17), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x2617307587a675f4ecd73a54a7b206162d751cabf3d9fd007bcca4de2c6f0649), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x1647be94c515178c7974a245624b642bb1ae6e2d4e1682087e362d7f98bc953f), p)
            {
                // internal linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(add(s1, s1), sum, p)
            }
            s0 := pow5(add(s0, 0x6e690b956e00b9e339dec49d675586f661f9b081ee3fa7696d73977658aa6fea), p)
            s1 := pow5(add(s1, 0x660b85bc22de06d476c47bf084ad436f59874f1d630c0f5c91fbef51d5e738c5), p)
            {
                // external linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(s1, sum, p)
            }
            s0 := pow5(add(s0, 0x32bf3d451b69dde075fc370eaa8c1b77b5c0bc2aab1c7b46da7ef9d1840b0419), p)
            s1 := pow5(add(s1, 0x73924b40beaa9c1ce4074c2154d1af4d658c09395a568b99b2fbcc3b5685e810), p)
            {
                // external linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(s1, sum, p)
            }
            s0 := pow5(add(s0, 0x17cbb3ee0adcb9d977e96e9152b36042925244fdd0aa184c7a89a58a2dc40097), p)
            s1 := pow5(add(s1, 0x29d76a821e3220775c552f6b5977ab94956e52b8dac36ef88ace050d553766a3), p)
            {
                // external linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(s1, sum, p)
            }
            s0 := pow5(add(s0, 0x62b1a6c06ab26881a1fe57eceac56b5aec0b96da7211557f4e27ec24296d7db6), p)
            s1 := pow5(add(s1, 0x0dfc474151e5c605a693a51ae8227cc0a99fdc4524fc2810c6eda9035d04334d), p)
            {
                // external linear layer
                let sum := add(s0, s1)
                s0 := addmod(s0, sum, p)
                s1 := addmod(s1, sum, p)
            }
            r0 := s0
            r1 := s1
        }
    }
}
