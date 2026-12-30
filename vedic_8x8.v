(* use_dsp = "no" *)
module vedic_8x8 (
    input  [7:0]  a,
    input  [7:0]  b,
    output [15:0] result
);
    // Four 4x4 Vedic multiplier blocks
    wire [7:0] q0, q1, q2, q3;

    vedic_4x4 m0 (.a(a[3:0]), .b(b[3:0]), .result(q0)); // LSB x LSB
    vedic_4x4 m1 (.a(a[3:0]), .b(b[7:4]), .result(q1)); // LSB x MSB
    vedic_4x4 m2 (.a(a[7:4]), .b(b[3:0]), .result(q2)); // MSB x LSB
    vedic_4x4 m3 (.a(a[7:4]), .b(b[7:4]), .result(q3)); // MSB x MSB

    // Combine partial products
    wire [15:0] mid;
    assign mid    = {8'b0, q0[7:4]} + {4'b0, q1} + {4'b0, q2};
    assign result = {q3, q0[3:0]} + {mid[11:0], 4'b0000};

endmodule