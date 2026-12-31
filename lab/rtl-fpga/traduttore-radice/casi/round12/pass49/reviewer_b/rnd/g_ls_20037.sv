//C clk=2
module su_g_ls_20037 #(parameter P = 0) (input [1:0] x, y, input g, output logic [1:0] z); if (P) begin always @(x or g) if (g) z = x ^ y; end else begin always @(y) z = x + y; end endmodule
module g_ls_20037(input clk, input [1:0] a, b, input [1:0] c, input e, output [1:0] oq0, output [1:0] oq1, output [1:0] oq2, output [1:0] oq3, output [1:0] oq4);
  wire [1:0] k0 = a & 2'd0;
  logic [1:0] k1; always_comb k1 = '0;
  logic [1:0] k2; always_comb k2 = '0;
  logic [1:0] m [3]; assign m[0] = b; assign m[1] = k2; logic [1:0] mr; always_ff @(posedge clk) mr <= k1; assign m[2] = mr;
  struct packed {logic [1:0] x, y;} s; assign s.x = b; assign s.y = k2;
  logic [1:0] q0 = 2'd1; always @(a) if (c[0]) q0 = ~s.x;
  logic [1:0] q1; always @(q0[0]) q1 = k1 & m[0];
  logic [1:0] q2; always @(k1 or s.x) q2 = s.y & m[1];
  logic [1:0] q3 = 2'd0; always_latch if (k2[0]) q3 = k1 ^ q0;
  logic [1:0] q4 = '1; always @(m[1]) q4 = s.y;
  assign oq0 = q0;
  assign oq1 = q1;
  assign oq2 = q2;
  assign oq3 = q3;
  assign oq4 = q4;
endmodule
