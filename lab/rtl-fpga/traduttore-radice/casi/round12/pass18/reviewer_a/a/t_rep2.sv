module t_rep2(input clk, input signed [2:0] a, input [2:0] b, output reg [7:0] y, z);
  always @(posedge clk) begin y = 0; repeat (a) y = y + 1; z = 0; repeat (b + 1'b1) z = z + 1; end
endmodule
