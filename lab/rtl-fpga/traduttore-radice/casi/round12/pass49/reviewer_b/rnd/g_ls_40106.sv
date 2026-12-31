//C clk=2
module su_g_ls_40106 #(parameter P = 0) (input [69:0] x, y, input g, output logic [69:0] z); if (P) begin always @(x or g) if (g) z = x ^ y; end else begin always @(y) z = x + y; end endmodule
module g_ls_40106(input clk, input [69:0] a, b, input [1:0] c, input e, output [69:0] oq0, output [69:0] oq1, output [69:0] oq2, output [69:0] oq3);
  wire [69:0] k0 = a & 70'd0;
  logic [69:0] m [3]; assign m[0] = b; assign m[1] = k0; logic [69:0] mr; always_ff @(posedge clk) mr <= b; assign m[2] = mr;
  struct packed {logic [69:0] x, y;} s; assign s.x = m[0]; assign s.y = k0;
  logic [69:0] q0 = '1; always @(negedge e) q0 <= m[2] + s.x;
  logic [69:0] q1; always_latch if (c[0]) q1 = b & q0;
  wire [69:0] q2; su_g_ls_40106 #(0) i2(k0, s.y, c[1], q2);
  logic [69:0] q3; always @(k0) if (c[0]) q3 = s.x;
  assign oq0 = q0;
  assign oq1 = q1;
  assign oq2 = q2;
  assign oq3 = q3;
endmodule
