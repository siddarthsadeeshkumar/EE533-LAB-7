`timescale 1ns / 1ps

module simd_core_tb;

    // ============================================
    // Testbench signals
    // ============================================
    reg         clk;
    reg         rst;
    reg  [8:0]  addressB;
    wire [63:0] memorydata;
    wire [63:0] writeback_stuff;
	 wire [31:0] debug_pc;
	 wire [31:0] debug_instruction;

    // ============================================
    // Instantiate DUT
    // ============================================
    simd_core uut (
        .clk             (clk),
        .rst             (rst),
        .addressB        (addressB),
        .memorydata      (memorydata),
        .writeback_stuff (writeback_stuff),
		  .debug_pc(debug_pc),
		  .debug_instruction(debug_instruction)
    );

    // ============================================
    // Clock: 10 ns period (100 MHz)
    // ============================================
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // ============================================
    // Reset + simulation control
    // ============================================
    initial begin
        rst      = 1;
        addressB = 9'h000;
        #10;
        rst = 0;

        // Let pipeline flush all MOVs and STRs
        #2000;

        // ----------------------------------------
        // Probe low addresses 0x000 - 0x00A
        // (in case R11 has a small positive value)
        // ----------------------------------------
        addressB = 9'h000; #20;
        addressB = 9'h001; #20;
        addressB = 9'h002; #20;
        addressB = 9'h003; #20;
        addressB = 9'h004; #20;
        addressB = 9'h005; #20;
        addressB = 9'h006; #20;
        addressB = 9'h007; #20;
        addressB = 9'h008; #20;
        addressB = 9'h009; #20;
        addressB = 9'h00A; #20;

        // ----------------------------------------
        // Probe high addresses 0x1F5 - 0x1FF
        // STR [R11, #-offset] with R11=0 wraps
        // into top of 9-bit word address space:
        //
        //   STR R4,  [R11-0x34]  word addr = (0-0x34)[10:2] = 0x1F9 (approx)
        //   STR R5,  [R11-0x30]  word addr = 0x1FA
        //   STR R6,  [R11-0x2c]  word addr = 0x1FA
        //   STR R7,  [R11-0x28]  word addr = 0x1FB
        //   STR R8,  [R11-0x24]  word addr = 0x1FB
        //   STR R9,  [R11-0x20]  word addr = 0x1FC
        //   STR R10, [R11-0x1c]  word addr = 0x1FC
        //   STR R12, [R11-0x18]  word addr = 0x1FD
        //   STR R14, [R11-0x14]  word addr = 0x1FE
        // ----------------------------------------
        addressB = 9'h1F5; #20;
        addressB = 9'h1F6; #20;
        addressB = 9'h1F7; #20;
        addressB = 9'h1F8; #20;
        addressB = 9'h1F9; #20;   // expect R4  = 2
        addressB = 9'h1FA; #20;   // expect R5  = 3 / R6 = 5
        addressB = 9'h1FB; #20;   // expect R7  = 4 / R8 = 7
        addressB = 9'h1FC; #20;   // expect R9  = 6 / R10 = 8
        addressB = 9'h1FD; #20;   // expect R12 = 10
        addressB = 9'h1FE; #20;   // expect R14 = 9
        addressB = 9'h1FF; #20;

        #500;
        $finish;
    end

    // ============================================
    // Monitor
    // ============================================
    initial begin
        $display("Time\t\tAddressB\tByteAddr\tMemData\t\t\t\tWriteback");
        $monitor("%0t\t0x%03h\t\t0x%04h\t\t0x%016h\t0x%016h",
                 $time,
                 addressB,
                 {addressB, 3'b000},
                 memorydata,
                 writeback_stuff);
    end

    // ============================================
    // Waveform dump
    // ============================================
    initial begin
        $dumpfile("simd_core_tb.vcd");
        $dumpvars(0, simd_core_tb);
    end

    // ============================================
    // Watchdog
    // ============================================
    initial begin
        #20000;
        $display("WATCHDOG: timeout at 20000 ns");
    end

endmodule
