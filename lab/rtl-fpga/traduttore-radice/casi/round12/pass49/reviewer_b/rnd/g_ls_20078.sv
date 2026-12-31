//C clk=2
module su_g_ls_20078 #(parameter P = 0) (input [69:0] x, y, input g, output logic [69:0] z); if (P) begin always @(x or g) if (g) z = x ^ y; end else begin always @(y) z = x + y; end endmodule
module g_ls_20078(input clk, input [69:0] a, b, input [1:0] c, input e, output [69:0] oq0, output [69:0] oq1, output [69:0] oq2, output [69:0] oq3, output [69:0] oq4);
  localparam [69:0] k0 = '1;
  wire [69:0] k1 = k0;
  logic [69:0] k2 = '1;
  localparam [69:0] k3 = 70'h65b3c19b5af14419a;
  logic [69:0] m [3]; assign m[0] = k1; assign m[1] = k1; logic [69:0] mr; always_ff @(posedge clk) mr <= k0; assign m[2] = mr;
  struct packed {logic [69:0] x, y;} s; assign s.x = k2; assign s.y = k2;
  logic [69:0] q0 = 70'h27cfa6f1693f2af4d4; always @(m[1][0]) q0 = c[0] ? a : s.y;
  wire [69:0] q1; su_g_ls_20078 #(1) i1(k3, k3, e, q1);
  logic [69:0] q2; always @(k3 or k1) q2 = k2 + b;
  logic [69:0] q3; always @(k0 or m[2][0]) if (c[1]) q3 = k3 & m[1];
  logic [69:0] q4; always @(k0[35:0]) if (c[0]) q4 = q1 & m[0];
  assign oq0 = q0;
  assign oq1 = q1;
  assign oq2 = q2;
  assign oq3 = q3;
  assign oq4 = q4;
endmodule
