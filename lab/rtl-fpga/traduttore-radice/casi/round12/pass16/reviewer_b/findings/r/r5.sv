module icg(input clk, en, te, output gclk); reg l; always @(clk or en or te) if (!clk) l = en | te; assign gclk = clk & l; endmodule
module rstsync(input clk, arst_n, output rst_n); reg [1:0] r; always @(posedge clk or negedge arst_n) if (!arst_n) r <= 0; else r <= {r[0], 1'b1}; assign rst_n = r[1]; endmodule
module div3(input clk, rst_n, output o); reg [1:0] p, q; always @(posedge clk or negedge rst_n) if (!rst_n) p <= 0; else p <= p == 2 ? 0 : p + 1; always @(negedge clk or negedge rst_n) if (!rst_n) q <= 0; else q <= q == 2 ? 0 : q + 1; assign o = p[1] | q[1]; endmodule
module cksoc(input clk, arst_n, en, te, sel, input [7:0] d, output [7:0] y, z, output reg [7:0] w); wire g, rn, d3; icg u0(clk, en, te, g); rstsync u1(clk, arst_n, rn); div3 u2(clk, rn, d3); reg [7:0] a, b, c; reg [1:0] dv;
  always @(posedge clk or negedge rn) if (!rn) dv <= 0; else dv <= dv + 1; wire mx = sel ? dv[1] : g;
  always @(posedge g or negedge rn) if (!rn) a <= 0; else a <= a + d; always @(posedge d3 or negedge rn) if (!rn) b <= 8'h80; else b <= {b[6:0], ^b} ^ a; always @(posedge dv[1] or negedge rn) if (!rn) c <= 0; else c <= b; always @(posedge mx) w <= a ^ c; assign y = b; assign z = c; endmodule
