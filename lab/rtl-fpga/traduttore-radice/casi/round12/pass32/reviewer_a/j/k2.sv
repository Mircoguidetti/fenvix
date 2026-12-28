module t(input clk, input [31:0] p, q, output reg less);
  always_ff @(posedge clk) less <= p < q;
endmodule
