module clkDivider(input clk, output reg clkOut);
reg [25:0]count;

initial begin
    count = 0;
    clkOut = 0;
end

always @(negedge clk)begin
    count <=count + 1;

    if(count == 2000000)begin
    clkOut = ~clkOut;
    count <=0;
    end
end

endmodule

