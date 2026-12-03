`timescale 1ns / 1ps

module lipsi_top #(parameter PROGRAM = 1) (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] ip,
    output wire [7:0] op
);
 
    // The memory lives inside cpu_core, so there is no separate ROM.
    cpu_core #(.PROGRAM(PROGRAM)) CPU (
        .clk(clk),
        .rst(rst),
        .ip (ip),
        .op (op)
    );
 
endmodule
 