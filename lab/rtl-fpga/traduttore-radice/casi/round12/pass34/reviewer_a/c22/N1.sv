module t(input clk, input [1:0] a, input [5:0] d, input e, output [5:0] q, output k);
 typedef struct packed {logic [5:0] v; logic x;} r_t; r_t m [0:3]; always @(posedge clk) m[a] = '{v: d, x: e};
 reg en = 0; always @(posedge clk) en <= ~en; reg [5:0] l; always_latch if (en) l = m[a].v; assign q = l;
 wire [1:0] z; assign z[1] = l[0] ^ z[0]; assign z[0] = m[a].x; assign k = z[1];
endmodule
