module top_MM(
    input clk,
    input rst,

    input [63:0] A_stream,
    input [63:0] B_stream,
    input wrenA,
    input wrenB,
    input start,
    input [2:0]D_control,
    output reg done,
    output reg [63:0] D_stream
);

reg [15:0] A_reg [0:3][0:3];
reg [15:0] B_reg [0:3][0:3];
reg [31:0] D_reg [0:3][0:3]; 

reg [3:0] wrA_ptr;
reg [3:0] wrB_ptr;

always @(posedge clk) begin
    if (rst) begin
        wrA_ptr <= 0;
        wrB_ptr <= 0;
    end else begin
        if (wrenA) begin
            A_reg[wrA_ptr][0] <= A_stream[15:0];
            A_reg[wrA_ptr][1] <= A_stream[31:16];
            A_reg[wrA_ptr][2] <= A_stream[47:32];
            A_reg[wrA_ptr][3] <= A_stream[63:48];
            wrA_ptr <= wrA_ptr + 1;
        end
        if (wrenB) begin
            B_reg[wrB_ptr][0] <= B_stream[15:0];
            B_reg[wrB_ptr][1] <= B_stream[31:16];
            B_reg[wrB_ptr][2] <= B_stream[47:32];
            B_reg[wrB_ptr][3] <= B_stream[63:48];
            wrB_ptr <= wrB_ptr + 1;
        end
    end
end

integer i,j;

always @(posedge clk) begin
    if (rst) begin
        done <= 0;
    end else if (start) begin

        for (i=0; i<4; i=i+1) begin
            for (j=0; j<4; j=j+1) begin
                D_reg[i][j] <=
                      A_reg[i][0]*B_reg[0][j]
                    + A_reg[i][1]*B_reg[1][j]
                    + A_reg[i][2]*B_reg[2][j]
                    + A_reg[i][3]*B_reg[3][j];
            end
        end

        done <= 1;
        
    end else begin
        done <= 0;
end
end
always@(*)
begin
case(D_control)
3'b000:D_stream<={D_reg[0][0],D_reg[0][1]};
3'b001:D_stream<={D_reg[0][2],D_reg[0][3]};
3'b010:D_stream<={D_reg[1][0],D_reg[1][1]};
3'b011:D_stream<={D_reg[1][2],D_reg[1][3]};
3'b100:D_stream<={D_reg[2][0],D_reg[2][1]};
3'b101:D_stream<={D_reg[2][4],D_reg[2][3]};
3'b110:D_stream<={D_reg[3][0],D_reg[3][1]};
3'b111:D_stream<={D_reg[3][2],D_reg[3][3]};
endcase
end
endmodule