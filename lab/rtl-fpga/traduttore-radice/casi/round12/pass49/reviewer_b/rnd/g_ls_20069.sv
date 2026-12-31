//C clk=2
module su_g_ls_20069 #(parameter P = 0) (input [1:0] x, y, input g, output logic [1:0] z); if (P) begin always @(x or g) if (g) z = x ^ y; end else begin always @(y) z = x + y; end endmodule
module g_ls_20069(input clk, input [1:0] a, b, input [1:0] c, input e, output [1:0] oq0, output [1:0] oq1, output [1:0] oq2, output [1:0] oq3, output [1:0] oq4);
  logic [1:0] k0; always_comb k0 = '1;
  logic [1:0] m [3]; assign m[0] = k0; assign m[1] = k0; logic [1:0] mr; always_ff @(posedge clk) mr <= b; assign m[2] = mr;
  struct packed {logic [1:0] x, y;} s; assign s.x = a; assign s.y = k0;
  logic [1:0] q0; always @(a or m[0][0]) if (e) q0 = m[2];
  logic [1:0] q1 = 2'd1; always @(k0 or b[0]) q1 = k0 + m[1];
  logic [1:0] q2 = '0; always @(posedge clk) q2 <= m[2] ^ q1;
  logic [1:0] q3; always @(posedge q1[0]) q3 <= ~m[1];
  logic [1:0] q4 = 2'd1; always @(q3 or q0) if (c[0]) q4 = q0;
  assign oq0 = q0;
  assign oq1 = q1;
  assign oq2 = q2;
  assign oq3 = q3;
  assign oq4 = q4;
endmodule
