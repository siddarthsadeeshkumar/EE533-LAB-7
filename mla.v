`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    15:53:16 03/04/2026 
// Design Name: 
// Module Name:    mla 
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//
// Dependencies: 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module mla(
    input [15:0] a,
    input [15:0] b,
	 input accOn,
    input [1:0] datatype,
    output wire [15:0] result_out
);

wire [15:0] y;
reg [15:0] result;

bf16_add_sub bf16_add_inst(
    .a_bf16(a),
    .b_bf16(b),
    .do_sub(0),    
    .y_bf16(y)
);

wire [15:0] acc_result;

assign acc_result = (datatype == 2'b01) ? y : (a+b);

always @(*) begin
	if(accOn) result = acc_result;
	else result = a;
	end
	
assign result_out = result;
endmodule
