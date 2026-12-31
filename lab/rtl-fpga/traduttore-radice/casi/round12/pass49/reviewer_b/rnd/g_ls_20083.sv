//C clk=2
module su_g_ls_20083 #(parameter P = 0) (input [3:0] x, y, input g, output logic [3:0] z); if (P) begin always @(x or g) if (g) z = x ^ y; end else begin always @(y) z = x + y; end endmodule
module g_ls_20083(input clk, input [3:0] a, b, input [1:0] c, input e, output [3:0] oq0, output [3:0] oq1, output [3:0] oq2, output [3:0] oq3);
  wire [3:0] k0 = 4'h2;
  wire [3:0] k1 = k0;
  logic [3:0] k2; assign k2 = '0;
  logic [3:0] m [3]; assign m[0] = a; assign m[1] = k0; logic [3:0] mr; always_ff @(posedge clk) mr <= a; assign m[2] = mr;
  struct packed {logic [3:0] x, y;} s; assign s.x = k0; assign s.y = k1;
  wire [3:0] q0; su_g_ls_20083 #(1) i0(b, k0, c[0], q0);
  logic [3:0] q1; always @(posedge clk) q1 <= ~b;
  logic [3:0] q2; always @(m[0] or k1) q2 = s.y + q1;
  wire [3:0] q3; su_g_ls_20083 #(1) i3(b, q2, e, q3);
  assign oq0 = q0;
  assign oq1 = q1;
  assign oq2 = q2;
  assign oq3 = q3;
endmodule
