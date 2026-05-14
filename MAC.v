`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/26/2026 10:07:52 PM
// Design Name: 
// Module Name: MAC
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


module MAC(A,B,control,Result);
input [31:0]A;
input [31:0]B;
input control;
output reg [31:0]Result;
always@(*)
begin
if(control)
Result=A[15:0]*B[15:0];
else
Result=A[31:0]+B[31:0];
end
endmodule
