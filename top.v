`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/26/2026 09:32:41 PM
// Design Name: 
// Module Name: top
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


module top(A,B,C,clk,rst,wrenA,wrenB);
input [15:0]A;
input [15:0]B;
input [31:0]C;
input clk;
input rst;
input wrenA;
input wrenB;
wire [15:0]A_out,B_out;
wire [31:0]C_out;
reg [3:0]addra_ld,addra_st,addrb_ld,addrb_st,addrc,addrR;
wire [31:0] R1,R2,R3,R4,R5,R6,R7,R8,R9,R10,R11,R12,R13,R14,R15,R16,
R17,R18,R19,R20,R21,R22,R23,R24,R25,R26,R27,R28,R29,R30,R31,R32,
R33,R34,R35,R36,R37,R38,R39,R40,R41,R42,R43,R44,R45,R46,R47,R48,
R49,R50,R51,R52,R53,R54,R55,R56,R57,R58,R59,R60,R61,R62,R63,R64;

//Address calculation
always@(posedge clk)
begin
if(rst)
begin
addra_st<=0;
addrb_st<=0;
end
else
begin
if(wrenA)
addra_st<=addra_st+1;
if(wrenB)
addrb_st<=addrb_st+1;
end
end

mem16 tmemA(.clka(clk),.addra(addra_st),.dataina(A),.wena(wrenA),.addrb(addra_ld),.dataoutb(A_out));
mem16 tmemB(.clka(clk),.addra(addrb_st),.dataina(B),.wena(wrenB),.addrb(addrb_ld),.dataoutb(B_out));
mem32 tmemC(.clka(clk),.addra(addrc_st),.dataina(C),.wena(wrenC),.addrb(addrc_ld),.dataoutb(C_out));

//Pipeline
//Pipeline
//Calculation

// ---- Row 1 ----
MAC M1 (.A(),.B(),.control(1),.Result(R1));   // c11 = a11*b11
MAC M2 (.A(),.B(),.control(1),.Result(R2));   // c11 = a12*b21
MAC M3 (.A(),.B(),.control(1),.Result(R3));   // c11 = a13*b31
MAC M4 (.A(),.B(),.control(1),.Result(R4));   // c11 = a14*b41

MAC M5 (.A(),.B(),.control(1),.Result(R5));   // c12 = a11*b12
MAC M6 (.A(),.B(),.control(1),.Result(R6));   // c12 = a12*b22
MAC M7 (.A(),.B(),.control(1),.Result(R7));   // c12 = a13*b32
MAC M8 (.A(),.B(),.control(1),.Result(R8));   // c12 = a14*b42

MAC M9 (.A(),.B(),.control(1),.Result(R9));   // c13 = a11*b13
MAC M10(.A(),.B(),.control(1),.Result(R10));  // c13 = a12*b23
MAC M11(.A(),.B(),.control(1),.Result(R11));  // c13 = a13*b33
MAC M12(.A(),.B(),.control(1),.Result(R12));  // c13 = a14*b43

MAC M13(.A(),.B(),.control(1),.Result(R13));  // c14 = a11*b14
MAC M14(.A(),.B(),.control(1),.Result(R14));  // c14 = a12*b24
MAC M15(.A(),.B(),.control(1),.Result(R15));  // c14 = a13*b34
MAC M16(.A(),.B(),.control(1),.Result(R16));  // c14 = a14*b44

// ---- Row 2 ----
MAC M17(.A(),.B(),.control(1),.Result(R17));  // c21 = a21*b11
MAC M18(.A(),.B(),.control(1),.Result(R18));  // c21 = a22*b21
MAC M19(.A(),.B(),.control(1),.Result(R19));  // c21 = a23*b31
MAC M20(.A(),.B(),.control(1),.Result(R20));  // c21 = a24*b41

MAC M21(.A(),.B(),.control(1),.Result(R21));  // c22 = a21*b12
MAC M22(.A(),.B(),.control(1),.Result(R22));  // c22 = a22*b22
MAC M23(.A(),.B(),.control(1),.Result(R23));  // c22 = a23*b32
MAC M24(.A(),.B(),.control(1),.Result(R24));  // c22 = a24*b42

MAC M25(.A(),.B(),.control(1),.Result(R25));  // c23 = a21*b13
MAC M26(.A(),.B(),.control(1),.Result(R26));  // c23 = a22*b23
MAC M27(.A(),.B(),.control(1),.Result(R27));  // c23 = a23*b33
MAC M28(.A(),.B(),.control(1),.Result(R28));  // c23 = a24*b43

MAC M29(.A(),.B(),.control(1),.Result(R29));  // c24 = a21*b14
MAC M30(.A(),.B(),.control(1),.Result(R30));  // c24 = a22*b24
MAC M31(.A(),.B(),.control(1),.Result(R31));  // c24 = a23*b34
MAC M32(.A(),.B(),.control(1),.Result(R32));  // c24 = a24*b44

// ---- Row 3 ----
MAC M33(.A(),.B(),.control(1),.Result(R33));  // c31 = a31*b11
MAC M34(.A(),.B(),.control(1),.Result(R34));  // c31 = a32*b21
MAC M35(.A(),.B(),.control(1),.Result(R35));  // c31 = a33*b31
MAC M36(.A(),.B(),.control(1),.Result(R36));  // c31 = a34*b41

MAC M37(.A(),.B(),.control(1),.Result(R37));  // c32 = a31*b12
MAC M38(.A(),.B(),.control(1),.Result(R38));  // c32 = a32*b22
MAC M39(.A(),.B(),.control(1),.Result(R39));  // c32 = a33*b32
MAC M40(.A(),.B(),.control(1),.Result(R40));  // c32 = a34*b42

MAC M41(.A(),.B(),.control(1),.Result(R41));  // c33 = a31*b13
MAC M42(.A(),.B(),.control(1),.Result(R42));  // c33 = a32*b23
MAC M43(.A(),.B(),.control(1),.Result(R43));  // c33 = a33*b33
MAC M44(.A(),.B(),.control(1),.Result(R44));  // c33 = a34*b43

MAC M45(.A(),.B(),.control(1),.Result(R45));  // c34 = a31*b14
MAC M46(.A(),.B(),.control(1),.Result(R46));  // c34 = a32*b24
MAC M47(.A(),.B(),.control(1),.Result(R47));  // c34 = a33*b34
MAC M48(.A(),.B(),.control(1),.Result(R48));  // c34 = a34*b44

// ---- Row 4 ----
MAC M49(.A(),.B(),.control(1),.Result(R49));  // c41 = a41*b11
MAC M50(.A(),.B(),.control(1),.Result(R50));  // c41 = a42*b21
MAC M51(.A(),.B(),.control(1),.Result(R51));  // c41 = a43*b31
MAC M52(.A(),.B(),.control(1),.Result(R52));  // c41 = a44*b41

MAC M53(.A(),.B(),.control(1),.Result(R53));  // c42 = a41*b12
MAC M54(.A(),.B(),.control(1),.Result(R54));  // c42 = a42*b22
MAC M55(.A(),.B(),.control(1),.Result(R55));  // c42 = a43*b32
MAC M56(.A(),.B(),.control(1),.Result(R56));  // c42 = a44*b42

MAC M57(.A(),.B(),.control(1),.Result(R57));  // c43 = a41*b13
MAC M58(.A(),.B(),.control(1),.Result(R58));  // c43 = a42*b23
MAC M59(.A(),.B(),.control(1),.Result(R59));  // c43 = a43*b33
MAC M60(.A(),.B(),.control(1),.Result(R60));  // c43 = a44*b43

MAC M61(.A(),.B(),.control(1),.Result(R61));  // c44 = a41*b14
MAC M62(.A(),.B(),.control(1),.Result(R62));  // c44 = a42*b24
MAC M63(.A(),.B(),.control(1),.Result(R63));  // c44 = a43*b34
MAC M64(.A(),.B(),.control(1),.Result(R64));  // c44 = a44*b44
//Pipeline
// -------- Row 1 --------
// c11
MAC MA1 (.A(R1),  .B(R2),  .control(0), .Result(RA1));
MAC MA2 (.A(R3),  .B(R4),  .control(0), .Result(RA2));  

// c12
MAC MA3 (.A(R5),  .B(R6),  .control(0), .Result(RA3));
MAC MA4 (.A(R7),  .B(R8),  .control(0), .Result(RA4));

// c13
MAC MA5 (.A(R9),  .B(R10), .control(0), .Result(RA5));  
MAC MA6 (.A(R11), .B(R12), .control(0), .Result(RA6));

// c14
MAC MA7 (.A(R13), .B(R14), .control(0), .Result(RA7)); 
MAC MA8 (.A(R15), .B(R16), .control(0), .Result(RA8)); 


// -------- Row 2 --------
// c21
MAC MA9  (.A(R17), .B(R18), .control(0), .Result(RA9));
MAC MA10 (.A(R19), .B(R20), .control(0), .Result(RA10));

// c22
MAC MA11 (.A(R21), .B(R22), .control(0), .Result(RA11));
MAC MA12 (.A(R23), .B(R24), .control(0), .Result(RA12));

// c23
MAC MA13 (.A(R25), .B(R26), .control(0), .Result(RA13));
MAC MA14 (.A(R27), .B(R28), .control(0), .Result(RA14));

// c24
MAC MA15 (.A(R29), .B(R30), .control(0), .Result(RA15));
MAC MA16 (.A(R31), .B(R32), .control(0), .Result(RA16));


// -------- Row 3 --------
// c31
MAC MA17 (.A(R33), .B(R34), .control(0), .Result(RA17));
MAC MA18 (.A(R35), .B(R36), .control(0), .Result(RA18));

// c32
MAC MA19 (.A(R37), .B(R38), .control(0), .Result(RA19));
MAC MA20 (.A(R39), .B(R40), .control(0), .Result(RA20));

// c33
MAC MA21 (.A(R41), .B(R42), .control(0), .Result(RA21));
MAC MA22 (.A(R43), .B(R44), .control(0), .Result(RA22));

// c34
MAC MA23 (.A(R45), .B(R46), .control(0), .Result(RA23));
MAC MA24 (.A(R47), .B(R48), .control(0), .Result(RA24));


// -------- Row 4 --------
// c41
MAC MA25 (.A(R49), .B(R50), .control(0), .Result(RA25));
MAC MA26 (.A(R51), .B(R52), .control(0), .Result(RA26));

// c42
MAC MA27 (.A(R53), .B(R54), .control(0), .Result(RA27));
MAC MA28 (.A(R55), .B(R56), .control(0), .Result(RA28));

// c43
MAC MA29 (.A(R57), .B(R58), .control(0), .Result(RA29));
MAC MA30 (.A(R59), .B(R60), .control(0), .Result(RA30));

// c44
MAC MA31 (.A(R61), .B(R62), .control(0), .Result(RA31));
MAC MA32 (.A(R63), .B(R64), .control(0), .Result(RA32));
//Pipeline

MAC MB1  (.A(RA1),  .B(RA2),  .control(0), .Result(C11));
MAC MB2  (.A(RA3),  .B(RA4),  .control(0), .Result(C12));
MAC MB3  (.A(RA5),  .B(RA6),  .control(0), .Result(C13));
MAC MB4  (.A(RA7),  .B(RA8),  .control(0), .Result(C14));

MAC MB5  (.A(RA9),  .B(RA10), .control(0), .Result(C21));
MAC MB6  (.A(RA11), .B(RA12), .control(0), .Result(C22));
MAC MB7  (.A(RA13), .B(RA14), .control(0), .Result(C23));
MAC MB8  (.A(RA15), .B(RA16), .control(0), .Result(C24));

MAC MB9  (.A(RA17), .B(RA18), .control(0), .Result(C31));
MAC MB10 (.A(RA19), .B(RA20), .control(0), .Result(C32));
MAC MB11 (.A(RA21), .B(RA22), .control(0), .Result(C33));
MAC MB12 (.A(RA23), .B(RA24), .control(0), .Result(C34));

MAC MB13 (.A(RA25), .B(RA26), .control(0), .Result(C41));
MAC MB14 (.A(RA27), .B(RA28), .control(0), .Result(C42));
MAC MB15 (.A(RA29), .B(RA30), .control(0), .Result(C43));
MAC MB16 (.A(RA31), .B(RA32), .control(0), .Result(C44));
endmodule
