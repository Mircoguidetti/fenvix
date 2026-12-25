module t_xc(input clk, input rst, input [7:0] a, output reg [7:0] y, z);
  always @(posedge clk or negedge rst) begin y <= y + a; if (!rst) y <= 0; end always @(negedge rst) z <= y;
endmodule
