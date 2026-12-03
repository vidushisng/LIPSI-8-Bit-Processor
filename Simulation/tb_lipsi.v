`timescale 1ns / 1ps
 
// HOW TO CHOOSE THE PROGRAM (simulation)
// Change ONLY the number in the next line:
//     PROGRAM = 1  ->  Fibonacci series (ends with PASS: acc = 0 at exit)
//     PROGRAM = 2  ->  add two numbers from the switches (4 switch tests)
// Then close the simulation and run Behavioral Simulation again.
// This number only affects simulation. The board uses the number in basys3_top.v.

localparam PROGRAM = 1;

module tb_lipsi;
 
    localparam PROGRAM = 1;          // 1 = Fibonacci, 2 = add two numbers
 
    reg        clk = 0;
    reg        rst = 1;
    reg  [7:0] ip  = 8'h00;
    wire [7:0] op;
 
    integer cycles;
    integer errors;
 
    lipsi_top #(.PROGRAM(PROGRAM)) dut (
        .clk(clk),
        .rst(rst),
        .ip (ip),
        .op (op)
    );
 
    // 100 MHz-style clock in simulation (10 ns period)
    always #5 clk = ~clk;
 
    // print every value the program sends out with the io instruction
    always @(posedge clk)
        if (!rst && dut.CPU.state == 3'd0 && dut.CPU.r_data == 8'hF0)
            $display("io: %0d", dut.CPU.acc);
 
    // print whenever the output port changes
    always @(op)
        $display("t=%0t  op=%0d (0x%02h)", $time, op, op);
 
    // set the switches, wait for the program to react, check the output
    task check_sum(input [7:0] sw, input [7:0] expected);
        begin
            ip = sw;
            repeat (60) @(posedge clk);      // longer than two program loops
            #1;
            if (op === expected)
                $display("PASS: switches=0x%02h -> op=%0d", sw, op);
            else begin
                $display("FAIL: switches=0x%02h -> op=%0d, expected %0d", sw, op, expected);
                errors = errors + 1;
            end
        end
    endtask
 
    initial begin
        #25 rst = 0;
        cycles = 0;
        errors = 0;
 
        if (PROGRAM == 1) begin
            // wait until the CPU halts (exit) or give up after 1000 cycles
            while (!dut.CPU.halted && cycles < 1000) begin
                @(posedge clk);
                cycles = cycles + 1;
            end
            #1;
 
            if (!dut.CPU.halted)
                $display("FAIL: timeout, the CPU never reached exit");
            else if (dut.CPU.acc == 8'h00)
                $display("PASS: acc = 0 at exit (%0d cycles)", cycles);
            else
                $display("FAIL: acc = %0d (0x%02h), expected 0", dut.CPU.acc, dut.CPU.acc);
        end
        else begin
            //            switches  expected sum (SW0-3 + SW4-7)
            check_sum(8'h43,  7);    // 3 + 4
            check_sum(8'hFF, 30);    // 15 + 15
            check_sum(8'h9A, 19);    // 10 + 9
            check_sum(8'h00,  0);    // 0 + 0
 
            if (errors == 0)
                $display("PASS: add program gave the right sum for every test");
            else
                $display("FAIL: %0d wrong result(s)", errors);
        end
 
        $finish;
    end
 
endmodule
 