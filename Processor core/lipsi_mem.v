`timescale 1ns / 1ps

// lipsi_mem: ONE memory of 512 bytes (like the original Lipsi)
//   addresses   0..255 : program
//   addresses 256..511 : registers (first 16 bytes) + data
// One read port (data arrives ONE clock after the address) and one write port

// PROGRAM selects which program is loaded when the design is built:
//   1 = Fibonacci series          2 = add two numbers from the switches

module lipsi_mem #(parameter PROGRAM = 1) (
    input  wire       clk,
    input  wire [8:0] r_addr,
    output reg  [7:0] r_data,
    input  wire       w_en,
    input  wire [8:0] w_addr,
    input  wire [7:0] w_data
);
    (* ram_style = "block" *) reg [7:0] mem [0:511];
    integer i;
 
    initial begin
        // Program half = FF (exit), so runaway execution stops.
        // Data half    = 00.
        for (i = 0; i < 512; i = i + 1)
            mem[i] = (i < 256) ? 8'hFF : 8'h00;
 
        if (PROGRAM == 1) begin
            // ---- Program 1: Fibonacci series (0 1 1 2 3 5 ... 233) ----
            mem[0]  = 8'hC7; mem[1]  = 8'h00;   // ldi 0
            mem[2]  = 8'h80;                    // st r0      r0 = 0
            mem[3]  = 8'hC7; mem[4]  = 8'h01;   // ldi 1
            mem[5]  = 8'h81;                    // st r1      r1 = 1
            mem[6]  = 8'hC7; mem[7]  = 8'h0E;   // ldi 14
            mem[8]  = 8'h83;                    // st r3      r3 = 14 (counter)
                                                // loop starts at address 9
            mem[9]  = 8'h70;                    // ld r0
            mem[10] = 8'hF0;                    // io         output r0
            mem[11] = 8'h70;                    // ld r0      (io overwrote A, so reload)
            mem[12] = 8'h01;                    // add r1     A = r0 + r1
            mem[13] = 8'h82;                    // st r2      r2 = new number
            mem[14] = 8'h71;                    // ld r1
            mem[15] = 8'h80;                    // st r0      r0 = old r1
            mem[16] = 8'h72;                    // ld r2
            mem[17] = 8'h81;                    // st r1      r1 = new number
            mem[18] = 8'h73;                    // ld r3
            mem[19] = 8'hC1; mem[20] = 8'h01;   // subi 1
            mem[21] = 8'h83;                    // st r3      counter - 1
            mem[22] = 8'hD3; mem[23] = 8'h09;   // brnz 9     repeat while counter != 0
            mem[24] = 8'hFF;                    // exit       (A = 0, so the testbench says PASS)
        end
        else if (PROGRAM == 2) begin
            // ---- Program 2: add two numbers from the switches (SW0-3 + SW4-7) ----
            mem[0]  = 8'hF0;                    // io
            mem[1]  = 8'h80;                    // st r0
            mem[2]  = 8'hC4; mem[3]  = 8'h0F;   // andi 0x0F
            mem[4]  = 8'h81;                    // st r1
            mem[5]  = 8'h70;                    // ld r0
            mem[6]  = 8'hC4; mem[7]  = 8'hF0;   // andi 0xF0
            mem[8]  = 8'hE1;                    // shr
            mem[9]  = 8'hE1;                    // shr
            mem[10] = 8'hE1;                    // shr
            mem[11] = 8'hE1;                    // shr
            mem[12] = 8'h01;                    // add r1
            mem[13] = 8'hF0;                    // io
            mem[14] = 8'hD0; mem[15] = 8'h01;   // br 1 (loop)
        end
    end
 
    // No reset here on purpose: this is what lets Vivado use block RAM.
    always @(posedge clk) begin
        if (w_en)
            mem[w_addr] <= w_data;
        r_data <= mem[r_addr];
    end
 
endmodule
 
