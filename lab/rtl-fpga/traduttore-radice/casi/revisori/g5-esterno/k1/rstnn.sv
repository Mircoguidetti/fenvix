module q(input clk, input rst, input en, input a, input [2:0] i, input [3:0] d, output [3:0] y);
 reg [3:0] r = 4'd3;
 wire rn = ~rst; always @(posedge clk, negedge rn) if (!rn) r <= 4'd12; else r <= d;
 assign y = r;
endmodule
