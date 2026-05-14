`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/26/2026 09:39:03 PM
// Design Name: 
// Module Name: mem16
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


module mem32(
    input clka,
    input clkb,
    input wena,
    input wenb,
	 input [4:0] addra,
	 input [4:0] addrb,
    input [15:0] dina,
    input [15:0] dinb,
    output [15:0] douta,
    output [15:0] doutb
    );
reg [15:0]mem[0:31];
reg [15:0]douta_synch;
reg [15:0]doutb_synch;
always@(posedge clka)
begin
if(wena)
mem[addra]<=dina;
douta_synch<=mem[addra];
end
assign douta=mem[addra];

always@(posedge clkb)
begin
if(wenb)
mem[addrb]<=dinb;
doutb_synch<=mem[addrb];
end
assign doutb=doutb;
endmodule
