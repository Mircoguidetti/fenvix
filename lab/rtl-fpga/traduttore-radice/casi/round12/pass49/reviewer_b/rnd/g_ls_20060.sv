//C clk=2
module su_g_ls_20060 #(parameter P = 0) (input [3:0] x, y, input g, output logic [3:0] z); if (P) begin always @(x or g) if (g) z = x ^ y; end else begin always @(y) z = x + y; end endmodule
module g_ls_20060(input clk, input [3:0] a, b, input [1:0] c, input e, output [3:0] oq0, output [3:0] oq1, output [3:0] oq2, output [3:0] oq3);
  logic [3:0] k0 = 4'd0;
  logic [3:0] k1 = '1;
  wire [3:0] k2 = k0;
  logic [3:0] m [3]; assign m[0] = a; assign m[1] = k2; logic [3:0] mr; always_ff @(posedge clk) mr <= a; assign m[2] = mr;
  struct packed {logic [3:0] x, y;} s; assign s.x = a; assign s.y = k1;
  logic [3:0] q0; always @(k0) q0 = ~s.x;
  logic [3:0] q1; always @(c[0] or k1[0]) if (c[0]) q1 = m[0] & k1;
  logic [3:0] q2; always @(m[0] or k0) q2 = m[1];
  logic [3:0] q3; always @(m[0][0] or s.x) q3 = q1[0] ? m[1] : m[2];
  assign oq0 = q0;
  assign oq1 = q1;
  assign oq2 = q2;
  assign oq3 = q3;
endmodule
