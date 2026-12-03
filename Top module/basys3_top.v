`timescale 1ns / 1ps


module basys3_top (
    input  wire       clk,        // 100 MHz clock
    input  wire       rst,        // reset button (btnL, pin W19)
    input  wire [7:0] ip,         // switches SW0-SW7
    output wire [7:0] op,         // LEDs LD0-LD7
    output wire [6:0] seg,        // 7-segment segments
    output wire [3:0] an,         // 7-segment digit select
    output wire       dp          // 7-segment decimal point
);
 
    // slow clock for the CPU
    wire cpu_clk;
    clkDivider DIV (.clk(clk), .clkOut(cpu_clk));
 
    // reset button synchronised to the CPU clock
    reg [1:0] rst_s = 2'b11;
    always @(posedge cpu_clk)
        rst_s <= {rst_s[0], rst};
 
// HOW TO CHOOSE THE PROGRAM (FPGA board)
// Change ONLY the number in .PROGRAM(...) below:
//     .PROGRAM(1)  ->  Fibonacci series (0 1 1 2 3 5 ... 233, then stops)
//     .PROGRAM(2)  ->  add two numbers (SW0-3 + SW4-7, shown on the display)
// Then run Synthesis, Implementation and Generate Bitstream, and program the board.
// This number only affects the board. The testbench uses the number in tb_lipsi.v.

    // the processor
    lipsi_top #(.PROGRAM(2)) LIPSI (
        .clk(cpu_clk),
        .rst(rst_s[1]),
        .ip (ip),
        .op (op)
    );
 
    // show the CPU output as a decimal number (uses the fast 100 MHz clock)
    seven_seg_driver DISPLAY (
        .clk  (clk),
        .value(op),
        .seg  (seg),
        .an   (an),
        .dp   (dp)
    );
 
endmodule
 