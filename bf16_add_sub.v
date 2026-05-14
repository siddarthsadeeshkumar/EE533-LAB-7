// bf16_add_sub_comb.v
// Combinational bfloat16 adder/subtractor.
// bfloat16: [15] sign, [14:7] exponent (8), [6:0] fraction (7).
// do_sub == 0 -> y = a + b
// do_sub == 1 -> y = a - b


module bf16_add_sub (
    input  wire [15:0] a_bf16,
    input  wire [15:0] b_bf16,
    input  wire        do_sub,    
    output reg  [15:0] y_bf16
);

    // invert b for subtraction
    wire [15:0] b_op = do_sub ? {~b_bf16[15], b_bf16[14:0]} : b_bf16;

    wire sign_a = a_bf16[15];
    wire [7:0] exp_a  = a_bf16[14:7];
    wire [6:0] frac_a = a_bf16[6:0];

    wire sign_b = b_op[15];
    wire [7:0] exp_b  = b_op[14:7];
    wire [6:0] frac_b = b_op[6:0];

    // special cases
    wire a_is_nan  = (exp_a == 8'hFF) && (frac_a != 0);
    wire b_is_nan  = (exp_b == 8'hFF) && (frac_b != 0);
    wire a_is_inf  = (exp_a == 8'hFF) && (frac_a == 0);
    wire b_is_inf  = (exp_b == 8'hFF) && (frac_b == 0);
    wire a_is_zero = (exp_a == 8'h00) && (frac_a == 0);
    wire b_is_zero = (exp_b == 8'h00) && (frac_b == 0);

    // implicit mantissas
    wire [7:0] mA0 = (exp_a == 8'h00) ? {1'b0, frac_a} : {1'b1, frac_a};
    wire [7:0] mB0 = (exp_b == 8'h00) ? {1'b0, frac_b} : {1'b1, frac_b};

    // internal regs
    reg [7:0] A_mant, B_mant;
    reg [7:0] result_frac8;
    reg result_sign;
    reg [8:0] result_exp;
    reg guard, sticky;

    integer shift;
    integer i;
    integer leading_pos;
    integer norm_shift;

    reg [31:0] A_ext, B_ext;
    reg [31:0] sum_ext;
    reg [31:0] shifted;

    reg lsb;
    reg [8:0] rounded8;

    always @(*) begin
        y_bf16 = 16'h0000;

        if (a_is_nan || b_is_nan) begin
            y_bf16 = {1'b0, 8'hFF, 7'h40};
        end 
        else if (a_is_inf && b_is_inf) begin
            if (a_bf16[15] != b_op[15])
                y_bf16 = {1'b0, 8'hFF, 7'h40};
            else
                y_bf16 = {a_bf16[15], 8'hFF, 7'h00};
        end 
        else if (a_is_inf) begin
            y_bf16 = {a_bf16[15], 8'hFF, 7'h00};
        end 
        else if (b_is_inf) begin
            y_bf16 = {b_op[15], 8'hFF, 7'h00};
        end 
        else if (a_is_zero && b_is_zero) begin
            y_bf16 = {a_bf16[15] & b_op[15], 8'h00, 7'h00};
        end 
        else if (a_is_zero) begin
            y_bf16 = b_op;
        end 
        else if (b_is_zero) begin
            y_bf16 = a_bf16;
        end 
        else begin
            // choose larger operand
            if ((exp_a > exp_b) || ((exp_a == exp_b) && (mA0 >= mB0))) begin
                A_mant = mA0;
                B_mant = mB0;
                result_sign = sign_a;
                shift = exp_a - exp_b;
                result_exp = exp_a;
            end else begin
                A_mant = mB0;
                B_mant = mA0;
                result_sign = sign_b;
                shift = exp_b - exp_a;
                result_exp = exp_b;
            end

            A_ext = {8'b0, A_mant, 16'b0};
            B_ext = {8'b0, B_mant, 16'b0};

            // alignment
            if (shift >= 32) begin
                B_ext = 32'b0;
                guard = 1'b0;
                sticky = (|B_mant);
            end else begin
                if (shift == 0) begin
                    guard = 1'b0;
                    sticky = 1'b0;
                end else begin
                    guard = B_ext[shift-1];
                    sticky = 1'b0;
                    for (i = 0; i <= shift-2; i = i + 1)
                        if (B_ext[i]) sticky = 1'b1;
                    B_ext = B_ext >> shift;
                end
            end

            // add/sub
            if (a_bf16[15] == b_op[15])
                sum_ext = A_ext + B_ext;
            else
                sum_ext = A_ext - B_ext;

            if (sum_ext == 32'b0) begin
                y_bf16 = {1'b0, 8'h00, 7'h00};
            end else begin
                // find leading 1
                leading_pos = -1;
                for (i = 31; i >= 0; i = i - 1)
                    if (sum_ext[i] && leading_pos == -1)
                        leading_pos = i;

                norm_shift = leading_pos - 23;

                guard = 1'b0;
                sticky = 1'b0;

                if (norm_shift > 0) begin
                    guard = sum_ext[norm_shift-1];
                    for (i = 0; i <= norm_shift-2; i = i + 1)
                        if (sum_ext[i]) sticky = 1'b1;
                    shifted = sum_ext >> norm_shift;
                    result_exp = result_exp + norm_shift;
                end else if (norm_shift < 0) begin
                    shifted = sum_ext << (-norm_shift);
                    result_exp = result_exp + norm_shift;
                end else begin
                    shifted = sum_ext;
                end

                result_frac8 = shifted[23:16];

                // round-to-nearest-even
                lsb = result_frac8[0];
                rounded8 = {1'b0, result_frac8};

                if (guard && (sticky || lsb))
                    rounded8 = rounded8 + 1'b1;

                if (rounded8[8]) begin
                    result_frac8 = 8'h80;
                    result_exp = result_exp + 1;
                end else begin
                    result_frac8 = rounded8[7:0];
                end

                // overflow / underflow
                if (result_exp >= 9'h1FF || result_exp[8])
                    y_bf16 = {result_sign, 8'hFF, 7'h00};
                else if (result_exp <= 0)
                    y_bf16 = {result_sign, 8'h00, 7'h00};
                else
                    y_bf16 = {result_sign, result_exp[7:0], result_frac8[6:0]};
            end
        end
    end

endmodule