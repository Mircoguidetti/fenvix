module dl(input g, input [5:0] d, output reg [5:0] q); always_latch if (g) q = d; endmodule
module t(input clk, input [5:0] d, input e, output [5:0] q, output k);
 reg [5:0] m; always @(posedge clk) m = d; reg en = 0; always @(posedge clk) en <= ~en;
 wire [5:0] l; dl u(en, m, l); assign q = l; wire [1:0] z; assign z[1] = l[0] ^ z[0]; assign z[0] = m[0] & e; assign k = z[1];
endmodule
