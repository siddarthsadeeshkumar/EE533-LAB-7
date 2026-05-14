module processing_element
(
    input [15:0] a,
    input [15:0] b,
	 input [1:0] peOp,
	 input [3:0] opcode, // opcode
	 input [1:0] shft_type,
    input [1:0] datatype,
    input [1:0] lane,
    input [3:0] mask,
    output wire [15:0] pe_out
);

wire lane_predicate = mask[lane];

reg [15:0] result;

wire [15:0] relu;
assign relu = ($signed(a) < 0) ? 16'b0 : a;

wire [2:0] comp_flag;

wire [15:0] y_mul_bf16;
wire [15:0] y_add_bf16;
wire [15:0] y_sub_bf16;

bf16_mul     mul_bf16(a, b, y_mul_bf16);
bf16_add_sub add_bf16(a, b, 0, y_add_bf16);
bf16_add_sub sub_bf16(a, b, 1, y_sub_bf16);

wire [15:0] mult_result;
wire [15:0] add_result;
wire [15:0] sub_result;

assign mult_result = (datatype == 2'b01) ? y_mul_bf16 : (a * b);
assign add_result  = (datatype == 2'b01) ? y_add_bf16 : (a + b);
assign sub_result  = (datatype == 2'b01) ? y_sub_bf16 : (a - b);

assign comp_flag[0] = ($signed(sub_result) > 0);
assign comp_flag[1] = (sub_result == 0);
assign comp_flag[2] = ($signed(sub_result) < 0);

//always @(posedge clk) begin
//    if (rst)
//        result <= 16'b0;
//    else begin
//        if (lane_predicate) begin
//            case(opcode)
//                4'd0: result <= add_result;
//                4'd1: result <= sub_result;
//                4'd2: result <= a & b;
//                4'd3: result <= a | b;
//                4'd4: result <= a ^ b;
//                4'd5: result <= a << b;
//                4'd6: result <= a >> b;
//                4'd7: result <= mult_result;
//                4'd8: result <= relu;
//                4'd9: result <= (comp_flag == 3'b010) ? 16'b1 : 16'b0;
//                default: result <= 16'b0;
//            endcase
//        end
//        else begin
//            result <= a;
//        end
//    end
//end
reg [63:0] a_next;
reg [63:0] offset_addr;

always @(*) begin
        // r typee instructions
        if (peOp == 2'b01) begin
            case (opcode)
                // and 
                4'b0000: result = a&b; 
				    // xor
                4'b0001: result = a^b;
				    // or
                4'b1100: result = a|b;                               
                // sub 
                4'b0010: result = sub_result;  
                // add
                4'b0100: result = add_result;         
                // cmp - flag only
                4'b1010: result = a;                             
                //  lsl
                4'b1101: result = (shft_type == 2'b00)? b << a :(b>>a)|(b<<(16 - a));    
					
            endcase
        end 

        // ===================================================================
        // LDR / STR  (ALU_op == 2'b00)
        //
        // opcode[3] = P (pre/post-index)
        // opcode[2] = U (up/down ? add or subtract offset)
        // opcode[1] = B (byte/word transfer)
        // opcode[0] = W (writeback enable)
        // ===================================================================
        else if (peOp == 2'b00) begin
            // U bit: add or subtract offset
            if (opcode[2]) offset_addr = a + b;
            else offset_addr = a - b;
            // P bit: pre-index vs post-index
            if (opcode[3]) begin
                // Pre-index: effective address is the offset address
                result = offset_addr;
                // W bit: writeback to base register
                if (opcode[0]) a_next = offset_addr;
                else a_next = a;
            end
            else begin
                // Post-index: use base address, always writeback
                result = a;
                a_next = offset_addr;
            end
        end
		  
		  else if (peOp == 2'b11)  // mult and mula
				result = mult_result;
        end 
		  
assign pe_out = result;

endmodule