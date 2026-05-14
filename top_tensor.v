`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/05/2026 07:57:26 PM
// Design Name: 
// Module Name: top_tensor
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


module top_tensor(input [63:0]A,input [63:0]B,input [63:0]C, input wrenA,wrenB,clk,rst,start,input [2:0]out_seq, output reg [63:0]result);
wire done;
reg [63:0]D;
wire D_control;
reg [63:0]result1,result2,result3,result4,result5,result6,result7,result8;

top_MM MM1(.clk(clk),.rst(rst),.A_stream(A),.B_stream(B),.wrenA(wrenA),.wrenB(wrenB),.start(start),.done(done),.D_stream(D),.D_control());


top_MM MM5(.clk(clk),.rst(rst),.A_stream(A),.B_stream(B),.wrenA(0),.wrenB(0),.start(start),.done(done),.D_stream(D),.D_control(3'b000));
top_MA MA1(.D_reg(D),.C(C),.clk(clk),.done(done),.Output(result1));


top_MM MM6(.clk(clk),.rst(rst),.A_stream(A),.B_stream(B),.wrenA(0),.wrenB(0),.start(start),.done(done),.D_stream(D),.D_control(3'b001));
top_MA MA2(.D_reg(D),.C(C),.clk(clk),.done(done),.Output(result2));


top_MM MM7(.clk(clk),.rst(rst),.A_stream(A),.B_stream(B),.wrenA(0),.wrenB(0),.start(start),.done(done),.D_stream(D),.D_control(3'b010));
top_MA MA3(.D_reg(D),.C(C),.clk(clk),.done(done),.Output(result3));


top_MM MM8(.clk(clk),.rst(rst),.A_stream(A),.B_stream(B),.wrenA(0),.wrenB(0),.start(start),.done(done),.D_stream(D),.D_control(3'b011));
top_MA MA4(.D_reg(D),.C(C),.clk(clk),.done(done),.Output(result4));


top_MM MM9(.clk(clk),.rst(rst),.A_stream(A),.B_stream(B),.wrenA(0),.wrenB(0),.start(start),.done(done),.D_stream(D),.D_control(3'b100));
top_MA MA5(.D_reg(D),.C(C),.clk(clk),.done(done),.Output(result5));


top_MM MM10(.clk(clk),.rst(rst),.A_stream(A),.B_stream(B),.wrenA(0),.wrenB(0),.start(start),.done(done),.D_stream(D),.D_control(3'b101));
top_MA MA6(.D_reg(D),.C(C),.clk(clk),.done(done),.Output(result6));


top_MM MM11(.clk(clk),.rst(rst),.A_stream(A),.B_stream(B),.wrenA(0),.wrenB(0),.start(start),.done(done),.D_stream(D),.D_control(3'b110));
top_MA MA7(.D_reg(D),.C(C),.clk(clk),.done(done),.Output(result7));


top_MM MM12(.clk(clk),.rst(rst),.A_stream(A),.B_stream(B),.wrenA(0),.wrenB(0),.start(start),.done(done),.D_stream(D),.D_control(3'b111));
top_MA MA8(.D_reg(D),.C(C),.clk(clk),.done(done),.Output(result8));

always@(*)
case (out_seq)
3'b000: result<=result1;
3'b001: result<=result2;
3'b010: result<=result3;
3'b011: result<=result4;
3'b100: result<=result5;
3'b101: result<=result6;
3'b110: result<=result7;
3'b111: result<=result8;
endcase


endmodule
