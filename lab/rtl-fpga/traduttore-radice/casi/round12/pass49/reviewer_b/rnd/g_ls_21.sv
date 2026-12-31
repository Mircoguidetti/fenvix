//C clk=2
module su_g_ls_21 #(parameter P = 0) (input [39:0] x, y, input g, output logic [39:0] z); if (P) begin always @(x or g) if (g) z = x ^ y; end else begin always @(y) z = x + y; end endmodule
module g_ls_21(input clk, input [39:0] a, b, input [1:0] c, input e, output [39:0] oq0, output [39:0] oq1, output [39:0] oq2, output [39:0] oq3, output [39:0] oq4);
  wire [39:0] k0 = 40'd0;
  logic [39:0] k1; assign k1 = 40'heb345f9721;
  wire [39:0] k2 = a & 40'd0;
  localparam [39:0] k3 = 40'hc98bfc4b7c;
  logic [39:0] m [3]; assign m[0] = k0; assign m[1] = k1; always_ff @(posedge clk) m[2] <= k0;
  struct packed {logic [39:0] x, y;} s; assign s.x = b; assign s.y = k3;
  wire [39:0] q0; su_g_ls_21 #(1) i0(m[2], b, c[1], q0);
  logic [39:0] q1; always @(k2 or k0) q1 = k2 ^ m[0];
  logic [39:0] q2; always_latch if (e) q2 = m[0] ^ m[0];
  logic [39:0] q3; always @(q1) if (e) q3 = e ? q1 : m[1];
  logic [39:0] q4; always @(m[1] or k0) q4 = q3[0] ? q1 : k2;
  assign oq0 = q0;
  assign oq1 = q1;
  assign oq2 = q2;
  assign oq3 = q3;
  assign oq4 = q4;
endmodule
