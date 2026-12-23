module q(input clk, input rst, input en, input a, input [2:0] i, input [3:0] d, output [3:0] y);
 reg [3:0] r = 4'd9;
 reg [1:0] c = 1; always @(posedge clk) if (en) {c[0], r[2:1]} <= d;
 assign y = r;
endmodule
