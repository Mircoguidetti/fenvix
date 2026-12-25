module t(input clk, input [31:0] in, output o);
  logic [64:0] a, b; logic c;
  assign o = 1'((a + b) >> 64) ^ c;
  always_ff @(posedge clk) begin a <= {in[0], 32'b0, in}; b <= {in[1], 32'b0, ~in}; c <= in[2]; end
endmodule
