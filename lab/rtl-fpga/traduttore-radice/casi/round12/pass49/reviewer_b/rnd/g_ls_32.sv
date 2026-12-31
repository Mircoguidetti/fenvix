//C clk=2
module su_g_ls_32 #(parameter P = 0) (input [7:0] x, y, input g, output logic [7:0] z); if (P) begin always @(x or g) if (g) z = x ^ y; end else begin always @(y) z = x + y; end endmodule
module g_ls_32(input clk, input [7:0] a, b, input [1:0] c, input e, output [7:0] oq0, output [7:0] oq1, output [7:0] oq2);
  localparam [7:0] k0 = 8'd0;
  logic [7:0] k1; always_ff @(posedge clk) k1 <= k1;
  wire [7:0] k2 = a & 8'd0;
  logic [7:0] m [3]; assign m[0] = a; assign m[1] = k1; always_ff @(posedge clk) m[2] <= k1;
  struct packed {logic [7:0] x, y;} s; assign s.x = a; assign s.y = k2;
  logic [7:0] q0 = 8'd1; always @(k1[0] or s.y) q0 = c[0] ? s.x : s.x;
  logic [7:0] q1; always @(s.y or c[0]) q1 = ~m[0];
  logic [7:0] q2; always @(c or m[2]) q2 = b + m[0];
  assign oq0 = q0;
  assign oq1 = q1;
  assign oq2 = q2;
endmodule
