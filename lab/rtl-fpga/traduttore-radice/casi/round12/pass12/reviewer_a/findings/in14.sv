module in14(input clk, input [7:0] d, output reg [7:0] q);
 reg [1:0] c; wire k = c == 3; initial begin c = 3; c <= 0; end always @(posedge clk) c <= c + d[0];
 always @(posedge k) q <= q + 7;
endmodule
