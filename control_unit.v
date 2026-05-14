// Control Unit: The control unit manages the fetch-decode-execute cycle using a single
// program counter. The control unit fetches one instruction per cycle, decodes, execute, and
// writes back the result

module control_unit(
    input [31:0] instruction,
    output reg regDst,
    output reg [1:0] peOp,
    output reg peSrc,
    output reg branch,
    output reg memWrite,
    output reg regWrite,
    output reg memtoReg,
	 output reg accOn
);

// 31:30 - can be reserved for selecting btw SIMD and Tensor
// 29:28 - data type 
// 25 - immediate
// 24:21 - command in processing element
// 20 - load
// 24 - link 

// arithmetic, data, branch
wire [1:0] data_type = instruction[29:28]; 
wire [1:0] type = instruction[27:26]; // 01 - ldr/str, 00 - data processing, 11- mul
wire immediate = instruction[25];
wire [3:0] opcode = instruction[24:21]; // processing element function
wire load = instruction[20]; // also for accumulate for mul
wire [3:0] rn = instruction[19:16];
wire [3:0] rd = instruction[15:12];
wire [11:0] op2 = instruction[11:0];
wire [3:0] rm = instruction[3:0];
wire link = instruction[24]; // branch


// mul and mula
wire [3:0] rs = instruction[11:8]; // connect to acc

always @(*) begin
    case(type) 
        2'b00: begin // data processing
            regDst = 1;
            peOp = 2'b01;
            peSrc = immediate;
            branch = 0;
            memWrite = 0;
            regWrite = 1;
            memtoReg = 0;
				accOn = 0;
        end
        2'b01: begin // load/ store 
            regDst = load;
            peOp = 2'b00;
            peSrc = 1;
            branch = 0;
            memWrite = ~load;
            regWrite = load;
            memtoReg = load; //X
				accOn = 0;
        end
		  
		  2'b11: begin // mul
				regDst = 1;
            peOp = 2'b11;
            peSrc = 0; //
            branch = 0;
            memWrite = 0;
            regWrite = 1;
            memtoReg = 0;
				accOn = load;
				end
    endcase
    if (({type,immediate} == 3'b101) && (link == 0)) begin //branch
        regDst = 0; //X
        peOp = 2'b00;
        peSrc = 0;
        branch = 1;
        memWrite = 0;
        regWrite = 0;
        memtoReg = 0; //X
		  accOn = 0;
    end
end

endmodule
