// bf16_mul_comb.v
// Combinational bfloat16 multiplier

module bf16_mul (
    input  wire [15:0] a,
    input  wire [15:0] b,
    output reg  [15:0] y
);

    // Extract fields
    wire sign_a = a[15];
    wire [7:0] exp_a  = a[14:7];
    wire [6:0] frac_a = a[6:0];

    wire sign_b = b[15];
    wire [7:0] exp_b  = b[14:7];
    wire [6:0] frac_b = b[6:0];

    // Special cases
    wire a_is_nan  = (exp_a == 8'hFF) && (frac_a != 0);
    wire b_is_nan  = (exp_b == 8'hFF) && (frac_b != 0);
    wire a_is_inf  = (exp_a == 8'hFF) && (frac_a == 0);
    wire b_is_inf  = (exp_b == 8'hFF) && (frac_b == 0);
    wire a_is_zero = (exp_a == 8'h00) && (frac_a == 0);
    wire b_is_zero = (exp_b == 8'h00) && (frac_b == 0);

    // Internal signals
    reg result_sign;
    reg [8:0] result_exp;   // allow overflow
    reg [7:0] mant_a, mant_b;
    reg [15:0] product;     // 8x8 multiply
    reg [7:0] result_mant;
    reg guard, sticky;

    integer i;

    always @(*) begin
        y = 16'h0000;

        // NaN handling
        if (a_is_nan || b_is_nan) begin
            y = {1'b0, 8'hFF, 7'h40}; // quiet NaN
        end
        // Inf * 0 -> NaN
        else if ((a_is_inf && b_is_zero) || (b_is_inf && a_is_zero)) begin
            y = {1'b0, 8'hFF, 7'h40};
        end
        // Inf handling
        else if (a_is_inf || b_is_inf) begin
            result_sign = sign_a ^ sign_b;
            y = {result_sign, 8'hFF, 7'h00};
        end
        // Zero handling
        else if (a_is_zero || b_is_zero) begin
            result_sign = sign_a ^ sign_b;
            y = {result_sign, 8'h00, 7'h00};
        end
        else begin
            // Normal multiplication

            // 1) Sign
            result_sign = sign_a ^ sign_b;

            // 2) Exponent
            result_exp = exp_a + exp_b - 8'd127;

            // 3) Mantissas with implicit bit
            mant_a = (exp_a == 0) ? {1'b0, frac_a} : {1'b1, frac_a};
            mant_b = (exp_b == 0) ? {1'b0, frac_b} : {1'b1, frac_b};

            // 4) Multiply (8x8 = 16 bits)
            product = mant_a * mant_b;

            // product range:
            // 1.0 * 1.0  -> 01.xxxx (bit14 = 1)
            // 1.999*1.999-> 11.xxxx (bit15 = 1)

            // 5) Normalize
            if (product[15]) begin
                // MSB is 1 -> shift right 1
                result_exp = result_exp + 1;
                result_mant = product[15:8];
                guard  = product[7];
                sticky = |product[6:0];
            end
            else begin
                result_mant = product[14:7];
                guard  = product[6];
                sticky = |product[5:0];
            end

            // 6) Round to nearest even
            if (guard && (sticky || result_mant[0])) begin
                result_mant = result_mant + 1;
                // handle mantissa overflow from rounding
                if (result_mant == 8'h00) begin
                    result_exp = result_exp + 1;
                end
            end

            // 7) Handle overflow/underflow
            if (result_exp >= 9'h1FF || result_exp[8]) begin
                y = {result_sign, 8'hFF, 7'h00}; // Inf
            end
            else if (result_exp <= 0) begin
                y = {result_sign, 8'h00, 7'h00}; // Underflow -> zero
            end
            else begin
                y = {result_sign, result_exp[7:0], result_mant[6:0]};
            end
        end
    end

endmodule