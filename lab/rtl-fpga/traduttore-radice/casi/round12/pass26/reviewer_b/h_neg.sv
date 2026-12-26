//C clk=2
module neg(input clk, input [2:0] i, input signed [7:0] s, input [7:0] u, output reg [7:0] q, output signed [9:0] r, output [7:0] m, output lt, output signed [7:0] dv, output [0:3][7:0] au);
  reg [8:1] v; reg [-1:6] w; always @(posedge clk) begin v[i+1] <= s[0]; w[i-1] <= u[0]; w[2 +: 2] <= u[2:1]; q <= v ^ w[-1:6]; end
  assign r = s - $signed({1'b0, u}); assign m = s % 8'sd7; assign lt = s < $signed(u); assign dv = s / 8'sd3; assign au = {u, s, ~u, 8'd5} >> i;
endmodule
