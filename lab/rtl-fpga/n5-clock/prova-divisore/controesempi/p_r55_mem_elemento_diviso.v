module t(input clk, input a, input [7:0] x, output [7:0] y);
  reg [3:0] sm [0:1];
  always @(posedge clk) if (a) begin sm[0] <= 4'd5; sm[1][1:0] <= x[1:0]; sm[1][3:2] <= x[3:2]; end
  assign y = {sm[1], sm[0]};
endmodule
