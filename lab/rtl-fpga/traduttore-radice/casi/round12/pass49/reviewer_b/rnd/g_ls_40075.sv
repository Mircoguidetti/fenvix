//C clk=2
module su_g_ls_40075 #(parameter P = 0) (input [69:0] x, y, input g, output logic [69:0] z); if (P) begin always @(x or g) if (g) z = x ^ y; end else begin always @(y) z = x + y; end endmodule
module g_ls_40075(input clk, input [69:0] a, b, input [1:0] c, input e, output [69:0] oq0, output [69:0] oq1);
  logic [69:0] k0; assign k0 = 70'd0;
  logic [69:0] k1; always_comb k1 = 70'h34bdaad4a98880cfe5;
  logic [69:0] k2 = 70'd1;
  logic [69:0] k3; initial k3 = '0;
  logic [69:0] m [3]; assign m[0] = k0; assign m[1] = k3; logic [69:0] mr; always_ff @(posedge clk) mr <= k1; assign m[2] = mr;
  struct packed {logic [69:0] x, y;} s; assign s.x = a; assign s.y = k1;
  logic [69:0] q0; always @(b or c) q0 = e ? m[0] : k1;
  logic [69:0] q1; always @(k1 or c) q1 = s.y;
  assign oq0 = q0;
  assign oq1 = q1;
endmodule
