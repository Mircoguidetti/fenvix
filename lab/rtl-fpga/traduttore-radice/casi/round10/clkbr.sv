module clkbr(input \clk[0] , input [7:0] d, output reg [7:0] y);
 always @(posedge \clk[0] ) y <= d;
endmodule
