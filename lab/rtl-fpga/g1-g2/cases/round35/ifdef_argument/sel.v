`define SEL(n,a,b) `ifdef n a `else b `endif
module sel(input clk, output reg [7:0] q); initial q=0; always @(posedge clk) q <= q + `SEL(FAST,8'd4,8'd1); endmodule
