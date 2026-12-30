module vedic_div_8 (
    input  [7:0] dividend,
    input  [7:0] divisor,
    output [7:0] quotient,
    output [7:0] remainder
);
    // Paravartya-Yojayet concept:
    // Divisor is complemented and applied to dividend
    // through successive multiply-and-subtract cycles

    reg [7:0]  quot_reg;
    reg [15:0] partial;
    reg [7:0]  comp_divisor;  // complement of divisor
    integer    i;

    always @(*) begin
        quot_reg     = 8'b0;
        partial      = 16'b0;
        comp_divisor = ~divisor + 1'b1;  // two's complement (Nikhilam)

        if (divisor == 8'b0) begin
            quot_reg = 8'hFF;   // error: division by zero
            partial  = 16'b0;
        end else begin
            partial[7:0] = dividend;

            for (i = 7; i >= 0; i = i - 1) begin
                // Shift partial remainder left
                partial = partial << 1;

                // Subtract divisor using complement addition
                // (A - B = A + ~B + 1, Nikhilam concept)
                if (partial[15:8] >= divisor) begin
                    partial[15:8] = partial[15:8] + comp_divisor;
                    quot_reg[i]   = 1'b1;
                end else begin
                    quot_reg[i]   = 1'b0;
                end
            end
        end
    end

    assign quotient  = quot_reg;
    assign remainder = partial[15:8];

endmodule