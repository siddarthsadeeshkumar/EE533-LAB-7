`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/25/2026 08:14:44 PM
// Design Name: 
// Module Name: Tensor_Unit_int16
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module MMU_int16(A,B,C,clk,reset,result);
input [15:0]A,B;
input [31:0]C;
input clk;
input reset;
output reg [32:0]result;

reg [31:0] mult;

always@(posedge clk)
begin
if(reset)

result<=32'h0;
mult<=A*B;
result<=mult+C;
end

endmodule
