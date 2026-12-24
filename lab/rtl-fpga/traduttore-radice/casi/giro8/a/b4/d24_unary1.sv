module d24_unary1(input clk, input a, input b, input [7:0] c, output reg [7:0] q, r, s); always @(posedge clk) begin q <= ~a; r <= !a + ~b; s <= -a + (~&c) + (^~c) - (~|c); end
endmodule
