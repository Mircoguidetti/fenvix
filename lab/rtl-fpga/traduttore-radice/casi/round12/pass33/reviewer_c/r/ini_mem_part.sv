module t(input clk, input [7:0] d, output [7:0] q);
  logic [7:0] m [0:3]; initial begin m[1] = 1; m[2] = 2; m[3] = 3; end assign m[0] = d; always_ff @(posedge clk) begin m[1] <= m[0]; m[2] <= m[1]; m[3] <= m[2]; end assign q = m[3];
endmodule
