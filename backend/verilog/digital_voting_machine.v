`timescale 1ns / 1ps
// ---------------------------------------------------------
// DIGITAL VOTING MACHINE - Pure Gate‑Level Implementation
// ---------------------------------------------------------
// Counts votes for 3 candidates (A, B, C) and finds the winner
// using 2‑bit encoded votes.
// Encoding:
//   01 -> Candidate A
//   10 -> Candidate B
//   11 -> Candidate C
//   00 -> Invalid (ignored)
// ---------------------------------------------------------

// -----------------
// 1. Full Adder
// -----------------
module full_adder(input a, input b, input cin, output sum, output cout);
    wire w1, w2, w3;
    xor (w1, a, b);
    xor (sum, w1, cin);
    and (w2, a, b);
    and (w3, w1, cin);
    or  (cout, w2, w3);
endmodule

// -----------------
// 2. Ripple Carry Adder (3‑bit)
// -----------------
module ripple_adder(input [2:0] a, input [2:0] b, output [2:0] sum, output cout);
    wire c1, c2;
    full_adder fa0(a[0], b[0], 1'b0, sum[0], c1);
    full_adder fa1(a[1], b[1], c1, sum[1], c2);
    full_adder fa2(a[2], b[2], c2, sum[2], cout);
endmodule

// -----------------
// 3. Vote Decoder (2‑bit → One‑hot)
// -----------------
module vote_decoder(input [1:0] vote, output A, output B, output C);
    assign A = (vote == 2'b01);
    assign B = (vote == 2'b10);
    assign C = (vote == 2'b11);
endmodule

// -----------------
// 4. Comparator (3‑bit greater‑than)
// -----------------
module comparator(input [2:0] A, input [2:0] B, output A_gt_B);
    assign A_gt_B = (A > B);
endmodule

// -----------------
// 5. Main Voting Machine
// -----------------
module digital_voting_machine(
    input [1:0] V1, V2, V3, V4,
    output [2:0] countA, countB, countC,
    output [1:0] winner
);
    // Decode votes (convert 2‑bit to one‑hot for A, B, C)
    wire A1,B1,C1,A2,B2,C2,A3,B3,C3,A4,B4,C4;
    vote_decoder d1(V1, A1, B1, C1);
    vote_decoder d2(V2, A2, B2, C2);
    vote_decoder d3(V3, A3, B3, C3);
    vote_decoder d4(V4, A4, B4, C4);

    // -----------------
    // Count votes for A
    // -----------------
    wire [2:0] A12, A34;
    wire cA1, cA2;
    ripple_adder addA1({2'b00, A1}, {2'b00, A2}, A12, cA1);
    ripple_adder addA2({2'b00, A3}, {2'b00, A4}, A34, cA2);
    ripple_adder addA3(A12, A34, countA, /*cout unused*/);

    // -----------------
    // Count votes for B
    // -----------------
    wire [2:0] B12, B34;
    wire cB1, cB2;
    ripple_adder addB1({2'b00, B1}, {2'b00, B2}, B12, cB1);
    ripple_adder addB2({2'b00, B3}, {2'b00, B4}, B34, cB2);
    ripple_adder addB3(B12, B34, countB, /*cout unused*/);

    // -----------------
    // Count votes for C
    // -----------------
    wire [2:0] C12, C34;
    wire cC1, cC2;
    ripple_adder addC1({2'b00, C1}, {2'b00, C2}, C12, cC1);
    ripple_adder addC2({2'b00, C3}, {2'b00, C4}, C34, cC2);
    ripple_adder addC3(C12, C34, countC, /*cout unused*/);

    // -----------------
    // Compare results to find winner
    // -----------------
    wire AgtB, AgtC, BgtA, BgtC, CgtA, CgtB;
    comparator cAB(countA, countB, AgtB);
    comparator cAC(countA, countC, AgtC);
    comparator cBA(countB, countA, BgtA);
    comparator cBC(countB, countC, BgtC);
    comparator cCA(countC, countA, CgtA);
    comparator cCB(countC, countB, CgtB);

    // -----------------
    // Determine final winner (2‑bit encoding)
    // -----------------
    assign winner = (AgtB && AgtC) ? 2'b01 :   // A wins
                    (BgtA && BgtC) ? 2'b10 :   // B wins
                    (CgtA && CgtB) ? 2'b11 :   // C wins
                    2'b00;                     // Tie or no clear winner
endmodule