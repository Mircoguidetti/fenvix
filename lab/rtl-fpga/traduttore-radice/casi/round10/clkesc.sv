module clkesc(input \clk-a , input [7:0] d, output reg [7:0] y);
 always @(posedge \clk-a ) y <= d;
endmodule
