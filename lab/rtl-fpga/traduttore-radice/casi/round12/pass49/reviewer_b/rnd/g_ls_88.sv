//C clk=2
module su_g_ls_88 #(parameter P = 0) (input [0:0] x, y, input g, output logic [0:0] z); if (P) begin always @(x or g) if (g) z = x ^ y; end else begin always @(y) z = x + y; end endmodule
module g_ls_88(input clk, input [0:0] a, b, input [1:0] c, input e, output [0:0] oq0, output [0:0] oq1, output [0:0] oq2);
  logic [0:0] k0; assign k0 = '0;
  logic [0:0] k1; always_comb k1 = 1'h1;
  logic [0:0] m [3]; assign m[0] = k0; assign m[1] = k1; always_ff @(posedge clk) m[2] <= b;
  struct packed {logic [0:0] x, y;} s; assign s.x = b; assign s.y = k0;
  wire [0:0] q0; su_g_ls_88 #(1) i0(m[2], k1, 1'b1, q0);
  logic [0:0] q1; always @(e or k1[0] or c[0]) if (c[1]) q1 = q0 + k0;
  logic [0:0] q2; always @(q1) q2 = ~k0;
  assign oq0 = q0;
  assign oq1 = q1;
  assign oq2 = q2;
endmodule
