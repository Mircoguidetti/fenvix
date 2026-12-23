module t(input clk, input [3:0] d, input en, output [3:0] y);
 reg [3:0] q; initial q = 4'd5;
 always @(posedge clk) if (en) q <= d;
 assign y = q;
endmodule
