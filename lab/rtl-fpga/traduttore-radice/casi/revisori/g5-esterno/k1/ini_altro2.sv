module q(input clk, input rst, input en, input a, input [2:0] i, input [3:0] d, output [3:0] y);
 reg [3:0] r;
 reg [3:0] s; initial s = 4'd7; initial r = s; always @(posedge clk) if (a) s <= d; always @(posedge clk) if (en) r <= d;
 assign y = r;
endmodule
