//C clk=2
module su_g_ls_45 #(parameter P = 0) (input [0:0] x, y, input g, output logic [0:0] z); if (P) begin always @(x or g) if (g) z = x ^ y; end else begin always @(y) z = x + y; end endmodule
module g_ls_45(input clk, input [0:0] a, b, input [1:0] c, input e, output [0:0] oq0, output [0:0] oq1, output [0:0] oq2);
  wire [0:0] k0 = 1'd1;
  logic [0:0] m [3]; assign m[0] = b; assign m[1] = k0; always_ff @(posedge clk) m[2] <= b;
  struct packed {logic [0:0] x, y;} s; assign s.x = m[0]; assign s.y = k0;
  logic [0:0] q0 = 1'd0; always @(b[0] or e or m[2]) if (e) q0 = k0[0] ? m[2] : m[1];
  logic [0:0] q1; always @(m[1] or s) q1 = k0[0] ? a : b;
  logic [0:0] q2; always @(negedge c[0] or posedge c[1]) if (k0[0]) q2 <= m[2] + m[2];
  assign oq0 = q0;
  assign oq1 = q1;
  assign oq2 = q2;
endmodule
