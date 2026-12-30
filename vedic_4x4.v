(* use_dsp = "no" *)
module vedic_4x4 (
    input  [3:0] a,
    input  [3:0] b,
    output [7:0] result
);
    // Four 2x2 Vedic multiplier blocks
    wire [3:0] q0, q1, q2, q3;

    vedic_2x2 m0 (.a(a[1:0]), .b(b[1:0]), .result(q0)); // LSB x LSB
    vedic_2x2 m1 (.a(a[1:0]), .b(b[3:2]), .result(q1)); // LSB x MSB
    vedic_2x2 m2 (.a(a[3:2]), .b(b[1:0]), .result(q2)); // MSB x LSB
    vedic_2x2 m3 (.a(a[3:2]), .b(b[3:2]), .result(q3)); // MSB x MSB

    // Combine partial products
    wire [7:0] mid;
    assign mid    = {4'b0000, q0[3:2]} + {2'b00, q1} + {2'b00, q2};
    assign result = {q3, q0[1:0]} + {mid[5:0], 2'b00};

endmodule