//C clk=2
module su_g_ls_7 #(parameter P = 0) (input [0:0] x, y, input g, output logic [0:0] z); if (P) begin always @(x or g) if (g) z = x ^ y; end else begin always @(y) z = x + y; end endmodule
module g_ls_7(input clk, input [0:0] a, b, input [1:0] c, input e, output [0:0] oq0, output [0:0] oq1, output [0:0] oq2, output [0:0] oq3);
  logic [0:0] k0; initial k0 = 1'd0;
  wire [0:0] k1 = 1'h0;
  localparam [0:0] k2 = '1;
  logic [0:0] m [3]; assign m[0] = a; assign m[1] = k2; always_ff @(posedge clk) m[2] <= k2;
  struct packed {logic [0:0] x, y;} s; assign s.x = m[1]; assign s.y = k0;
  logic [0:0] q0; always_latch if (c[0]) q0 = ~s.x;
  logic [0:0] q1; always @(posedge clk or posedge e) if (c[1]) q1 <= m[0];
  logic [0:0] q2 = '1; always @(k1 or m[0] or s.x) if (c[1]) q2 = c[0] ? s.x : q1;
  logic [0:0] q3; always_latch if (e) q3 = ~k1;
  assign oq0 = q0;
  assign oq1 = q1;
  assign oq2 = q2;
  assign oq3 = q3;
endmodule
