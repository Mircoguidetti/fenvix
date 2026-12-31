//C clk=2
module su_g_ls_75 #(parameter P = 0) (input [1:0] x, y, input g, output logic [1:0] z); if (P) begin always @(x or g) if (g) z = x ^ y; end else begin always @(y) z = x + y; end endmodule
module g_ls_75(input clk, input [1:0] a, b, input [1:0] c, input e, output [1:0] oq0, output [1:0] oq1, output [1:0] oq2, output [1:0] oq3, output [1:0] oq4);
  logic [1:0] k0; initial k0 = 2'd0;
  logic [1:0] k1; assign k1 = 2'd1;
  wire [1:0] k2 = a & 2'd0;
  logic [1:0] m [3]; assign m[0] = a; assign m[1] = k2; always_ff @(posedge clk) m[2] <= a;
  struct packed {logic [1:0] x, y;} s; assign s.x = m[0]; assign s.y = k2;
  logic [1:0] q0; always @(k0) q0 = e ? s.x : s.x;
  logic [1:0] q1 = '0; always @(s or k0 or a[0]) q1 = ~m[1];
  wire [1:0] q2; su_g_ls_75 #(1) i2(b, m[0], 1'b1, q2);
  logic [1:0] q3 = '1; always @(k2) q3 = m[1] & a;
  logic [1:0] q4; always_latch if (k1[0]) q4 = c[1] ? m[1] : m[2];
  assign oq0 = q0;
  assign oq1 = q1;
  assign oq2 = q2;
  assign oq3 = q3;
  assign oq4 = q4;
endmodule
