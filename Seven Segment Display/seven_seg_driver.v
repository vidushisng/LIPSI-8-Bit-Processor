`timescale 1ns / 1ps

// seven_seg_driver
// Shows an 8-bit value (0-255) as a decimal number on the Basys3 display.
// The 4 digits share one set of segment wires, so we light ONE digit at a time
// and switch between them fast (about 95 times per second) - the eye sees all
// of them lit. Uses the seg_7 decoder (active low).
// Leading zeros are blanked. The leftmost digit stays off.


module seven_seg_driver (
    input  wire       clk,        // 100 MHz board clock (NOT the slow CPU clock)
    input  wire [7:0] value,      // number to show
    output wire [6:0] seg,        // {g,f,e,d,c,b,a}, active low
    output reg  [3:0] an,         // digit select, active low (an[0] = rightmost)
    output wire       dp          // decimal point, active low
);

    assign dp = 1'b1;             // decimal point off

    // split the number into decimal digits
    wire [3:0] hundreds = value / 100;
    wire [3:0] tens     = (value % 100) / 10;
    wire [3:0] ones     = value % 10;

    // blank leading zeros (4'hF = blank in seg_7)
    wire [3:0] d_hund = (value >= 100) ? hundreds : 4'hF;
    wire [3:0] d_tens = (value >= 10)  ? tens     : 4'hF;

    // refresh counter: the top 2 bits choose which digit is lit
    reg [19:0] refresh = 20'd0;
    always @(posedge clk)
        refresh <= refresh + 1'b1;

    wire [1:0] sel = refresh[19:18];

    reg [3:0] digit;
    always @(*) begin
        case (sel)
            2'd0:    begin digit = ones;   an = 4'b1110; end   // rightmost
            2'd1:    begin digit = d_tens; an = 4'b1101; end
            2'd2:    begin digit = d_hund; an = 4'b1011; end
            default: begin digit = 4'hF;   an = 4'b1111; end   // leftmost: off
        endcase
    end

    seg_7 DECODER (.Q(digit), .seg(seg));

endmodule
