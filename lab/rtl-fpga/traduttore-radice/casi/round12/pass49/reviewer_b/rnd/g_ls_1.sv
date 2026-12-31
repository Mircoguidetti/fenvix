//C clk=2
module su_g_ls_1 #(parameter P = 0) (input [69:0] x, y, input g, output logic [69:0] z); if (P) begin always @(x or g) if (g) z = x ^ y; end else begin always @(y) z = x + y; end endmodule
module g_ls_1(input clk, input [69:0] a, b, input [1:0] c, input e, output [69:0] oq0, output [69:0] oq1, output [69:0] oq2, output [69:0] oq3);
  logic [69:0] k0; assign k0 = 70'he886bce93e5a2ae38;
  wire [69:0] k1 = a & 70'd0;
  wire [69:0] k2 = k0;
  wire [69:0] k3 = '1;
  logic [69:0] m [3]; assign m[0] = a; assign m[1] = k2; always_ff @(posedge clk) m[2] <= b;
  struct packed {logic [69:0] x, y;} s; assign s.x = k1; assign s.y = k0;
  logic [69:0] q0 = 70'd0; always @(posedge clk) q0 <= ~s.y;
  logic [69:0] q1 = 70'd0; always @(m[2]) q1 = m[2];
  logic [69:0] q2; always @(q0 or m[0]) q2 = b + m[1];
  wire [69:0] q3; su_g_ls_1 #(0) i3(s.x, q0, k0[0], q3);
  assign oq0 = q0;
  assign oq1 = q1;
  assign oq2 = q2;
  assign oq3 = q3;
endmodule
