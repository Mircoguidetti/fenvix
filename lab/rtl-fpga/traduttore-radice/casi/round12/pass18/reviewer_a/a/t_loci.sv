module t_loci(input clk, input [7:0] a, output reg [7:0] y);
  always @(posedge clk) begin : b static int c = 5; c = c + a; y <= c; end
endmodule
