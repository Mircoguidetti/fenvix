module t(input clk, input [2:0] oe, input [7:0] a, b, c, output wire [7:0] y, output reg [7:0] r, output [15:0] p, output logic [6:0] seg); wire [7:0] bus; assign bus = oe[0] ? a : 8'hzz; assign bus = oe[1] && !oe[0] ? b : 8'hzz; assign bus = oe[1:0] == 0 ? c : 8'bz; assign y = bus; always @(posedge clk) r <= #1 bus + r;
  function signed [15:0] m(input signed [7:0] x, input [7:0] u); m = x * $signed({1'b0, u}); endfunction assign p = m(a, b);
  always_comb case (r[3:0]) 4'h0: seg = 7'h3f; 4'h1: seg = 7'h06; 4'h2: seg = 7'h5b; 4'h3: seg = 7'h4f; 4'h4: seg = 7'h66; 4'h5: seg = 7'h6d; 4'h6: seg = 7'h7d; 4'h7: seg = 7'h07; 4'h8: seg = 7'h7f; 4'h9: seg = 7'h6f; default: seg = 7'h40; endcase
endmodule
