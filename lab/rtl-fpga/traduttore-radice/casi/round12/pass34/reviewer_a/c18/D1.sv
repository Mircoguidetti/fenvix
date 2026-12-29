module t(input clk, input s, input [5:0] d, input e, output [5:0] q, output k);
 reg [5:0] m; always @(posedge clk) m = d; reg en = 0; always @(posedge clk) en <= ~en;
 reg [5:0] l [0:1]; always @* if (en) l[s] = m; assign q = l[s]; wire [1:0] z; assign z[1] = q[0] ^ z[0]; assign z[0] = m[0] & e; assign k = z[1];
endmodule
