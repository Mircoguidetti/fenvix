module t(input clk, input [7:0] d, output [7:0] q);
  logic [7:0] m [0:3]; for (genvar i = 0; i < 4; i++) begin if (i == 0) assign m[0] = d; else begin initial m[i] = 8'(i); always_ff @(posedge clk) m[i] <= m[i-1]; end end assign q = m[3];
endmodule
