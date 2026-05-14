`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/05/2026 07:48:13 PM
// Design Name: 
// Module Name: top_MA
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


module top_MA(input [63:0]D_reg,input [63:0]C,input clk,rst, input done, output reg [63:0]Output);
always@(clk)
begin
if(rst)
Output<=0;
if(done)
Output<=D_reg+C;
end
endmodule
