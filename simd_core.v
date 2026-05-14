
module simd_core(
    input clk,
    input rst,
	 input  [8:0]  addressB,        
    output [63:0] memorydata,     
    output [63:0] writeback_stuff,
	 output [31:0] debug_pc,
	 output [31:0] debug_instruction

);

// IF stage 

wire [31:0] instruction_stage2;
wire [31:0] pc;
wire [31:0] branch_addr;
wire branch_taken;
wire [31:0] pc_next;



program_counter prog_count(.clk(clk), .reset(rst), .branch(branch_taken), .branch_addr(branch_addr), .pc_next(pc_next), .pc(pc));

imem imem1 (
    .clk(clk),
    .addr(pc[9:2]),
    .dout(instruction_stage2)
);

assign debug_pc = pc;
assign debug_instruction = instruction_stage2;
// ID stage
 
reg [31:0] pc_next_stage2;

// control unit
wire [1:0] peOp;
wire peSrc;
wire branch;
wire memWrite;
wire regWrite;
wire memtoReg;
wire regDst;
wire accOn;

control_unit cu_inst(
    .instruction(instruction_stage2),
    .regDst(regDst),
    .peOp(peOp),
    .peSrc(peSrc),
    .branch(branch),
    .memWrite(memWrite),
    .regWrite(regWrite),
    .memtoReg(memtoReg),
	 .accOn(accOn)
);


// register file

wire [1:0] data_type = instruction_stage2[29:28]; 
wire [1:0] type = instruction_stage2[27:26]; 
wire immediate = instruction_stage2[25];
wire [3:0] cmd = instruction_stage2[24:21]; // processing element function
wire load = instruction_stage2[20];
wire [3:0] rn = instruction_stage2[19:16];
wire [3:0] rd = instruction_stage2[15:12];
wire [11:0] op2 = instruction_stage2[11:0];
wire [3:0] rm = instruction_stage2[3:0];
wire link = instruction_stage2[24];
wire [3:0] rs = instruction_stage2[11:8];

wire [3:0] wreg_addr_stage2 = rd;
wire [3:0] reg1_addr_stage2 = rn;
wire [3:0] reg2_addr_stage2 = (regDst == 1) ? rm : rd;
wire [3:0] reg3_addr_stage2 = rs;

wire [63:0] reg1_data_stage2;
wire [63:0] reg2_data_stage2;
wire [63:0] reg3_data_stage2;

reg regWrite_stage5;
wire [63:0] wData_stage5;
reg [3:0] wreg_addr_stage5; 


register_file reg_file(
    .clk(clk),
    .rst(rst),
    .r1addr(reg1_addr_stage2),
    .r2addr(reg2_addr_stage2),
	 .r3addr(reg3_addr_stage2),
    .wena(regWrite_stage5),
    .waddr(wreg_addr_stage5),
    .wdata(wData_stage5),
    .r1data(reg1_data_stage2),
    .r2data(reg2_data_stage2),
	 .r3data(reg3_data_stage2)
);


// branch 
wire [1:0] type_stage2 = instruction_stage2[27:26];
wire [4:0] shft_amt = instruction_stage2[11:7];
wire [1:0] shft_type = instruction_stage2[6:5];

wire [31:0] se_offset; // have to change 
// //If type is 2'b10 (B, BL), sign extend the 24-bit offset and shift left by 2, else sign extend the 12-bit offset and shift left by 2
assign se_offset = (type_stage2 == 2'b10) ?
						 {{6{1'b0}}, instruction_stage2[23:0], 2'b00}:
						 {{20{1'b0}}, instruction_stage2[11:0]};
						 
						 
 
assign branch_addr = pc + 32'd4 + se_offset;

assign branch_taken = branch;


// for mov
wire [63:0] reg1_data_update;
assign reg1_data_update = (cmd == 4'b1101) ? {{11{1'b0}},shft_amt,{11{1'b0}},shft_amt,{11{1'b0}},shft_amt,{11{1'b0}},shft_amt}: reg1_data_stage2; // gotta check width


// pipeline stage 

reg [3:0] wreg_addr_stage3;
reg [63:0] reg1_data_stage3;
reg [63:0] reg2_data_stage3;
reg [63:0] reg3_data_stage3;
reg [31:0] se_offset_stage3;

// control signals 
// reg regDst_stage3;

reg [1:0] peOp_stage3;
reg peSrc_stage3;
reg memWrite_stage3;
reg memtoReg_stage3;
reg regWrite_stage3;
reg [3:0] cmd_stage3;
reg [1:0] data_type_stage3;

// inst
reg accOn_stage3;
reg [1:0] shft_type_stage3;

always @(posedge clk) begin
    if (rst) begin
        wreg_addr_stage3 <= 4'b0;
        reg1_data_stage3 <= 64'b0;
        reg2_data_stage3 <= 64'b0;
		  reg3_data_stage3 <= 64'b0;
        data_type_stage3 <= 2'b00;
        // branch_addr_stage3<=32'b0;
        se_offset_stage3<=32'b0;
		  shft_type_stage3 <= 2'b0;
        // nzcv_flags_stage3 <= 4'b0;
        //regDst_stage3 <= 0;
        peOp_stage3 <= 2'b0;
        peSrc_stage3 <= 0;
        // branch_stage3 <= 0;
        memWrite_stage3 <= 0;
        memtoReg_stage3 <= 0;
        regWrite_stage3 <= 0;
        cmd_stage3 <= 4'b0;
		  accOn_stage3 <= 0;
    end 
    // else if (branch_stage3) begin                          
    //     wreg_addr_stage3 <= 4'b0;
    //     reg1_data_stage3 <= 128'b0;
    //     reg2_data_stage3 <= 128'b0;
    //     // branch_addr_stage3<=32'b0;
    //     // se_offset_stage3<=32'b0;
    //     // nzcv_flags_stage3 <= 4'b0;
    //     // regDst_stage3 <= 0;
    //     peOp_stage3 <= 2'b0;
    //     peSrc_stage3 <= 0;
    //     // branch_stage3 <= 0;
    //     memWrite_stage3 <= 0;
    //     memtoReg_stage3 <= 0;
    //     regWrite_stage3 <= 0;
    // end
    else begin
        wreg_addr_stage3 <= wreg_addr_stage2;
        reg1_data_stage3 <= reg1_data_update;
        reg2_data_stage3 <= reg2_data_stage2;
		  reg3_data_stage3 <= reg3_data_stage2;
        //branch_stage3 <= branch_taken;
        //branch_addr_stage3 <= branch_addr;
        se_offset_stage3 <= se_offset;
		  shft_type_stage3 <= shft_type;
        // regDst_stage3 <= regDst;
        peOp_stage3 <= peOp;
        peSrc_stage3 <= peSrc;
        memWrite_stage3 <= memWrite;
        memtoReg_stage3 <= memtoReg;
        regWrite_stage3 <= regWrite;
        cmd_stage3 <= cmd;
        data_type_stage3 <= data_type;
		  accOn_stage3 <= accOn;
    end
end

// EX stage

wire [15:0] r1data_lane0 = reg1_data_stage3[15:0];
wire [15:0] r2data_lane0 = reg2_data_stage3[15:0];
wire [15:0] r1data_lane1 = reg1_data_stage3[31:16];
wire [15:0] r2data_lane1 = reg2_data_stage3[31:16];
wire [15:0] r1data_lane2 = reg1_data_stage3[47:32];
wire [15:0] r2data_lane2 = reg2_data_stage3[47:32];
wire [15:0] r1data_lane3 = reg1_data_stage3[63:48];
wire [15:0] r2data_lane3 = reg2_data_stage3[63:48];


wire [15:0] pe0_leg1 = r1data_lane0;
wire [15:0] pe0_leg2 = peSrc_stage3?(se_offset_stage3[15:0]):(r2data_lane0); // change widths

wire [15:0] pe1_leg1 = r1data_lane1;
wire [15:0] pe1_leg2 = peSrc_stage3?(se_offset_stage3[15:0]):(r2data_lane1);

wire [15:0] pe2_leg1 = r1data_lane2;
wire [15:0] pe2_leg2 = peSrc_stage3?(se_offset_stage3[15:0]):(r2data_lane2);

wire [15:0] pe3_leg1 = r1data_lane3;
wire [15:0] pe3_leg2 = peSrc_stage3?(se_offset_stage3[15:0]):(r2data_lane3);

// if peSrc is 1, pe_leg2 is the sign-extended offset, else pe_leg2 is reg2 data

wire [3:0] mask = 4'b1111; // i think SIMD doesn't need this 

wire [63:0] pe_out_data_1;

// need to integrate tensor unit: can use data_type field for this...can add enable pin to the processing element if tensor is used

processing_element pe0(
    .a(pe0_leg1),
    .b(pe0_leg2),
	 .peOp(peOp_stage3),
    .opcode(cmd_stage3),
	 .shft_type(shft_type_stage3),
    .datatype(data_type_stage3),
    .lane(2'b00),
    .mask(mask),
    .pe_out(pe_out_data_1[15:0])
);


processing_element pe1(
    .a(pe1_leg1),
    .b(pe1_leg2),
	 .peOp(peOp_stage3),
    .opcode(cmd_stage3),
	 .shft_type(shft_type_stage3),
    .datatype(data_type_stage3),
    .lane(2'b01),
    .mask(mask),
    .pe_out(pe_out_data_1[31:16])
);

processing_element pe2(
    .a(pe2_leg1),
    .b(pe2_leg2),
	 .peOp(peOp_stage3),
    .opcode(cmd_stage3),
	 .shft_type(shft_type_stage3),
    .datatype(data_type_stage3),
    .lane(2'b10),
    .mask(mask),
    .pe_out(pe_out_data_1[47:32])
);

processing_element pe3(
    .a(pe3_leg1),
    .b(pe3_leg2),
	 .peOp(peOp_stage3),
    .opcode(cmd_stage3),
	 .shft_type(shft_type_stage3),
    .datatype(data_type_stage3),
    .lane(2'b11),
    .mask(mask),
    .pe_out(pe_out_data_1[63:48])
);

// pipeline
reg [63:0] pe_out_data_stage_acc;
reg [1:0] data_type_stage_acc;
reg [63:0] reg3_data_stage_acc;
reg accOn_stage_acc;
reg [3:0] wreg_addr_stage_acc;
reg [63:0] reg1_data_stage_acc; 
reg [63:0] reg2_data_stage_acc;
reg memWrite_stage_acc;
reg memtoReg_stage_acc;
reg regWrite_stage_acc;


always @(posedge clk) begin 
	if(rst) begin
		pe_out_data_stage_acc <= 64'b0;
		data_type_stage_acc <= 0;
		accOn_stage_acc <= 0;
		reg3_data_stage_acc <= 64'b0;
		wreg_addr_stage_acc <= 4'b0;
		reg1_data_stage_acc <= 64'b0;
		reg2_data_stage_acc <= 64'b0;
		memWrite_stage_acc <= 0;
		memtoReg_stage_acc <= 0;
		regWrite_stage_acc <= 0;
		
		end
	else begin
		pe_out_data_stage_acc <= pe_out_data_1;
		data_type_stage_acc <= data_type_stage3;
		accOn_stage_acc <= accOn_stage3;
		reg3_data_stage_acc <= reg3_data_stage3;
		wreg_addr_stage_acc <= wreg_addr_stage3;
		reg1_data_stage_acc <= reg1_data_stage3;
		reg2_data_stage_acc <= reg2_data_stage3;
		memWrite_stage_acc <= memWrite_stage3;
		memtoReg_stage_acc <= memtoReg_stage3;
		regWrite_stage_acc <= regWrite_stage3;
		
	end
		
end

// acc stage

wire [63:0] pe_out_data;

mla mla0(
    .a(pe_out_data_stage_acc[15:0]),
    .b(reg3_data_stage_acc[15:0]),
	 .accOn(accOn_stage_acc),
    .datatype(data_type_stage_acc),
    .result_out(pe_out_data[15:0])
);

mla mla1(
    .a(pe_out_data_stage_acc[31:16]),
    .b(reg3_data_stage_acc[31:16]),
	 .accOn(accOn_stage_acc),
    .datatype(data_type_stage_acc),
    .result_out(pe_out_data[31:16])
);

mla mla2(
    .a(pe_out_data_stage_acc[47:32]),
    .b(reg3_data_stage_acc[47:32]),
	 .accOn(accOn_stage_acc),
    .datatype(data_type_stage_acc),
    .result_out(pe_out_data[47:32])
);

mla mla3(
    .a(pe_out_data_stage_acc[63:48]),
    .b(reg3_data_stage_acc[63:48]),
	 .accOn(accOn_stage_acc),
    .datatype(data_type_stage_acc),
    .result_out(pe_out_data[63:48])
);


// pipeline

reg [3:0] wreg_addr_stage4; 
reg [63:0]reg1_data_stage4;
reg [63:0]reg2_data_stage4;
reg [63:0] pe_out_data_stage4;
reg memWrite_stage4;
reg memtoReg_stage4;
reg regWrite_stage4;

always @(posedge clk) begin
    if (rst) begin
        wreg_addr_stage4 <= 4'b0;
	    reg1_data_stage4 <= 64'b0;
	    reg2_data_stage4 <= 64'b0;

    // control signals
        memWrite_stage4 <= 0;
        memtoReg_stage4 <= 0;
        regWrite_stage4 <= 0;

    // alu data
        pe_out_data_stage4 <= 64'b0;
    end else begin
        wreg_addr_stage4 <= wreg_addr_stage_acc;
	    reg1_data_stage4 <= reg1_data_stage_acc;
	    reg2_data_stage4 <= reg2_data_stage_acc;

    // control signals
        memWrite_stage4 <= memWrite_stage_acc;
        memtoReg_stage4 <= memtoReg_stage_acc;
        regWrite_stage4 <= regWrite_stage_acc;

    // alu
        pe_out_data_stage4 <= pe_out_data;
    end
end


// data memory 

wire [63:0] dmemData;
wire [8:0] addressB;
wire [63:0] memorydata;

dmem dmem1 (
    .clka(clk),                     
    .wea(memWrite_stage4),           
    .addra(pe_out_data_stage4[10:2]),         
    .dina(reg2_data_stage4),               
    .douta(dmemData),         
    
    // Port B - not used, tie off to prevent warnings
    .clkb(clk),
    //.web(1'b0),
    .addrb(addressB),
    //.dinb(64'b0),
    .doutb(memorydata)                 
);


// pipeline 
reg [63:0]reg1_data_stage5;
reg [63:0]reg2_data_stage5;
reg [63:0] pe_out_data_stage5;
reg memtoReg_stage5;

always @(posedge clk) begin               
    if (rst) begin
        wreg_addr_stage5 <= 4'b0;
        memtoReg_stage5 <= 0;
        regWrite_stage5 <= 0;
        pe_out_data_stage5 <= 64'b0;

    end else begin
        wreg_addr_stage5 <= wreg_addr_stage4;
        memtoReg_stage5 <= memtoReg_stage4;
        regWrite_stage5 <= regWrite_stage4;
        pe_out_data_stage5 <= pe_out_data_stage4;
    end
end

// writeback 
wire [63:0] writeback_stuff;

assign wData_stage5 =(memtoReg_stage5)?(dmemData):(pe_out_data_stage5);
assign writeback_stuff = wData_stage5;

endmodule