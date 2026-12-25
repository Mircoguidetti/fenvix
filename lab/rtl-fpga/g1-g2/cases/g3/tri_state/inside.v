module z1(input clk, input [3:0] a, input e, output reg [3:0] q, output y);  // a z that stays inside, and a casez
  wire [3:0] t = e ? a : 4'bz; reg s; always @* casez (a) 4'b1???: s = 1; 4'bzz11: s = 0; default: s = e; endcase
  always @(posedge clk) q <= t + 1; assign y = s;
endmodule
