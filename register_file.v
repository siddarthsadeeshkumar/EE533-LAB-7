// Register File: The GPU core should address 2 or more registers (at least 64-bit wide). The
// registers may be shared with an AI-acceleration module for maximum matrix and/or vector
// operations. Each instruction specifies the data type, and the execution unit processes all 4
// packed elements in parallel within a single clock cycle. 

module register_file(
    input clk,
    input rst,
    input [3:0] r1addr,
    input [3:0] r2addr,
	 input [3:0] r3addr,
    input wena,
    input [3:0] waddr,
    input [63:0] wdata,
    output [63:0] r1data,
    output [63:0] r2data,
	 output [63:0] r3data
);

reg [63:0] rf [15:0];

always @(posedge clk) begin
    if (rst) begin
        rf[0] <= 64'd0;
        rf[1] <= 64'd0;
        rf[2] <= 64'd0;
        rf[3] <= 64'd0;
        rf[4] <= 64'd0;
        rf[5] <= 64'd0;
        rf[6] <= 64'd0;
        rf[7] <= 64'd0;
		rf[8] <= 64'd0;
        rf[9] <= 64'd0;
        rf[10] <= 64'd0;
        rf[11] <= 64'd0;
        rf[12] <= 64'd0;
        rf[13] <= 64'd0;
        rf[14] <= 64'd0;
        rf[15] <= 64'd0;
    end 
	 else  begin
			rf[15] <= {64'd0}; //pc
			rf[13] <= 64'h1000100010001000; //sp
			rf[11] <= 64'h0034003400340034;  //fp
	end
	 if (wena) begin
        rf[waddr] <= wdata;
    end
end
    assign r1data = rf[r1addr];
    assign r2data = rf[r2addr];
	 assign r3data = rf[r3addr];

endmodule
