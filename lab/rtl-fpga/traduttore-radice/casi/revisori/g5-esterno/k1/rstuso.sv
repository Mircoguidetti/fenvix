module q(input clk, input rst, input en, input a, input [2:0] i, input [3:0] d, output [3:0] y);
 reg [3:0] r = 4'd3;
 always @(posedge clk, negedge rst) if (!rst) r <= 4'd12; else if (rst & en) r <= d;
 assign y = r;
endmodule
