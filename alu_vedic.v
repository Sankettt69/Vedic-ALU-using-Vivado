module alu_vedic (
    input      [7:0]  a,
    input      [7:0]  b,
    input      [3:0]  opcode,
    output reg [15:0] result,
    output reg        zero_flag,
    output reg        carry_flag,
    output reg        overflow_flag,
    output reg        valid_flag
);

    // --- Vedic Multiplier (Urdhva-Tiryagbhyam) ---
    wire [15:0] mul_result;
    vedic_8x8 multiplier (
        .a(a), .b(b),
        .result(mul_result)
    );

    // --- Vedic Divider (Paravartya-Yojayet) ---
    wire [7:0] div_quotient;
    wire [7:0] div_remainder;
    vedic_div_8 divider (
        .dividend (a),
        .divisor  (b),
        .quotient (div_quotient),
        .remainder(div_remainder)
    );

    // --- ADD: Sankalana-Vyavakalanabhyam sutra ---
    // Groups bits and manages carry in parallel
    wire [8:0] add_full = {1'b0, a} + {1'b0, b};

    // --- SUB: Nikhilam Navatashcaramam Dashatah sutra ---
    // A - B = A + (~B) + 1  (complement subtraction)
    wire [7:0] b_complement = ~b + 1'b1;
    wire [8:0] sub_full     = {1'b0, a} + {1'b0, b_complement};

    always @(*) begin

        // Default all outputs
        result        = 16'b0;
        zero_flag     = 1'b0;
        carry_flag    = 1'b0;
        overflow_flag = 1'b0;
        valid_flag    = 1'b1;

        case (opcode)

            // -------- ARITHMETIC --------

            4'b0000: begin  // ADD (Sankalana-Vyavakalanabhyam)
                result        = {8'b0, add_full[7:0]};
                carry_flag    = add_full[8];
                overflow_flag = (~a[7] & ~b[7] & result[7]) |
                                ( a[7] &  b[7] & ~result[7]);
            end

            4'b0001: begin  // SUB (Nikhilam - complement method)
                result        = {8'b0, sub_full[7:0]};
                carry_flag    = sub_full[8];
                overflow_flag = (~a[7] &  b[7] & result[7]) |
                                ( a[7] & ~b[7] & ~result[7]);
            end

            4'b0010: begin  // MUL (Urdhva-Tiryagbhyam)
                result = mul_result;
            end

            4'b0011: begin  // DIV (Paravartya-Yojayet)
                if (b == 8'b0) begin
                    valid_flag = 1'b0;
                    result     = 16'hFFFF;
                end else begin
                    result = {div_quotient, div_remainder};
                end
            end

            // -------- LOGIC --------
            // (Boolean logic, Nikhilam for complements)

            4'b0100: begin  // AND
                result = {8'b0, a & b};
            end

            4'b0101: begin  // OR
                result = {8'b0, a | b};
            end

            4'b0110: begin  // XOR
                result = {8'b0, a ^ b};
            end

            4'b0111: begin  // XNOR (Nikhilam complement on XOR)
                result = {8'b0, ~(a ^ b)};
            end

            4'b1000: begin  // NOT (Nikhilam complement)
                result = {8'b0, ~a};
            end

            4'b1001: begin  // NAND (Nikhilam complement on AND)
                result = {8'b0, ~(a & b)};
            end

            4'b1010: begin  // NOR (Nikhilam complement on OR)
                result = {8'b0, ~(a | b)};
            end

            // 1011, 1100 unused

            // -------- SHIFT / TRANSFER --------
            // (Base-2 multiply/divide concept)

            4'b1101: begin  // SHL (×2 in base-2)
                result     = {8'b0, a << 1};
                carry_flag = a[7];
            end

            4'b1110: begin  // SHR (÷2 in base-2)
                result     = {8'b0, a >> 1};
                carry_flag = a[0];
            end

            4'b1111: begin  // PASS A
                result = {8'b0, a};
            end

            default: begin
                result = 16'b0;
            end

        endcase

        zero_flag = (result == 16'b0);
    end

endmodule