module systolic_4x4 #(
    parameter DW = 16,
    parameter AW = 32
)(
    input clk,
    input reset,

    input  [DW*4-1:0] a_in,  // left edge inputs
    input  [DW*4-1:0] b_in,  // top edge inputs
    input  [DW*4-1:0] c,
    output reg [AW-1:0] R
    
);

    // Internal wires for interconnect
    wire [DW-1:0] a_wire [0:3][0:3];
    wire [DW-1:0] b_wire [0:3][0:3];
    wire [AW-1:0] c_out [0:3][0:3];
    genvar i,j;

    generate
        for (i=0; i<4; i=i+1) begin: row
            for (j=0; j<4; j=j+1) begin: col

                wire [DW-1:0] a_src;
                wire [DW-1:0] b_src;

                // Left edge injection
                assign a_src = (j==0) ? a_in[DW*(i+1)-1:DW*i] : a_wire[i][j-1];

                // Top edge injection
                assign b_src = (i==0) ? b_in[DW*(i+1)-1:DW*i] : b_wire[i-1][j];

                pe #(.DW(DW), .AW(AW)) pe_inst (
                    .clk(clk),
                    .reset(reset),
                    .a_in(a_src),
                    .b_in(b_src),
                    .a_out(a_wire[i][j]),
                    .b_out(b_wire[i][j]),
                    .acc_out(c_out[i][j])
                );
            end
        end
    endgenerate
     R<=c_out[i][j]+c[AW*(i+1)-1:AW*i];
endmodule