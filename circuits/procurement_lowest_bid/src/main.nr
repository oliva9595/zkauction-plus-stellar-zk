use dep::poseidon::poseidon2::Poseidon2;
global N: u32 = 8;

fn hash2(left: Field, right: Field) -> Field {
    Poseidon2::hash([left, right], 2)
}

fn main(
    bids: [Field; N],
    blindings: [Field; N],
    active: [bool; N],
    auction_id: pub Field,
    buyer: pub Field,
    token_id: pub Field,
    commitments: pub [Field; N],
    reserve_max_price: pub Field,
    second_price: pub bool,
    winner_index: pub u32,
    clearing_price: pub Field
) {
    for i in 0..N {
        let c = hash2(bids[i], blindings[i]);
        let expected = if active[i] { c } else { 0 };
        assert(commitments[i] == expected);
    }
    
    let domain_binding = hash2(auction_id, hash2(buyer, token_id));
    assert(domain_binding != 0);
    
    let mut min_val: u64 = 0xFFFFFFFFFFFFFFFF;
    let mut min_idx: u32 = 0;
    let mut second_min_val: u64 = 0xFFFFFFFFFFFFFFFF;
    let mut found_active = false;
    
    for i in 0..N {
        let bi = bids[i] as u64;
        if active[i] {
            if bi < min_val {
                second_min_val = min_val; 
                min_val = bi; 
                min_idx = i;
                found_active = true;
            } else if bi < second_min_val {
                second_min_val = bi;
            }
        }
    }
    
    assert(found_active);
    assert(winner_index == min_idx);
    assert(min_val <= reserve_max_price as u64);
    
    let expected_price: u64 = if second_price {
        if second_min_val > reserve_max_price as u64 { reserve_max_price as u64 } else { second_min_val }
    } else { 
        min_val 
    };
    
    assert(clearing_price as u64 == expected_price);
}

#[test]
fn test_lowest_price_winner() {
    let bids = [150, 90, 70, 0, 0, 0, 0, 0];
    let blindings = [1, 2, 3, 0, 0, 0, 0, 0];
    let active = [true, true, true, false, false, false, false, false];
    let mut commitments = [0; 8];
    for i in 0..3 { 
        commitments[i] = hash2(bids[i] as Field, blindings[i] as Field); 
    }
    main(bids.map(|x| x as Field), blindings.map(|x| x as Field), active,
         1, 2, 3, commitments, 100, false, 2, 70);
}

#[test(should_fail)]
fn test_above_reserve_max_price() {
    let bids = [150, 190, 170, 0, 0, 0, 0, 0];
    let blindings = [1, 2, 3, 0, 0, 0, 0, 0];
    let active = [true, true, true, false, false, false, false, false];
    let mut commitments = [0; 8];
    for i in 0..3 { 
        commitments[i] = hash2(bids[i] as Field, blindings[i] as Field); 
    }
    // Should fail because min bid (150) > reserve_max_price (100)
    main(bids.map(|x| x as Field), blindings.map(|x| x as Field), active,
         1, 2, 3, commitments, 100, false, 0, 150);
}
