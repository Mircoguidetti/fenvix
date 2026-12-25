module t_xb(input clk, input rst, input [7:0] a, output reg [7:0] y, z);
  always @(posedge clk or posedge rst) begin if (rst) begin y <= 0; end else y <= y + a; z <= y; end
endmodule
