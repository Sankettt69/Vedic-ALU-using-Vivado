(* use_dsp = "no" *)
module vedic_2x2 (
    input  [1:0] a,
    input  [1:0] b,
    output [3:0] result
);
    wire p00, p01, p10, p11;
    wire sum1, carry1;

    // Vertical and crosswise partial products
    // (Urdhva-Tiryagbhyam sutra)
    assign p00 = a[0] & b[0];   // vertical   - bit 0
    assign p01 = a[0] & b[1];   // crosswise  - middle
    assign p10 = a[1] & b[0];   // crosswise  - middle
    assign p11 = a[1] & b[1];   // vertical   - bit 3

    // Middle column sum
    assign sum1   = p01 ^ p10;
    assign carry1 = p01 & p10;

    // Final result bits
    assign result[0] = p00;
    assign result[1] = sum1;
    assign result[2] = p11 ^ carry1;
    assign result[3] = p11 & carry1;

endmodule