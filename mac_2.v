module pe #(
    parameter DW = 16,
    parameter AW = 32
)(
    input clk,
    input reset,

    input [DW-1:0] a_in,
    input [DW-1:0] b_in,

    output reg [DW-1:0] a_out,
    output reg [DW-1:0] b_out,

    output reg [AW-1:0] acc_out
);

    reg [AW-1:0] acc;

    always @(posedge clk) begin
        if (reset) begin
            a_out  <= 0;
            b_out  <= 0;
            acc    <= 0;
            acc_out <= 0;
        end else begin
            // Forward data (systolic movement)
            a_out <= a_in;
            b_out <= b_in;

            // MAC
            acc <= acc + (a_in * b_in);
            acc_out <= acc;
        end
    end

endmodule