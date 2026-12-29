module t(input clk, clk2, input [5:0] d, input e, output [5:0] q, output k);
 reg [5:0] m; always @(posedge clk) m = d;
 reg en = 0; always @(posedge clk2) en <= ~en;
 reg [5:0] l; always @* if (en) l = m; assign q = l; wire [1:0] z; assign z[1] = l[0] ^ z[0]; assign z[0] = m[0] & e; assign k = z[1];
endmodule
