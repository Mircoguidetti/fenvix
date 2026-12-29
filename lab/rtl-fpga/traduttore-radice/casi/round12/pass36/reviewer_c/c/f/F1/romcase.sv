module t(input logic clk, input logic [7:0] a, output logic [15:0] q); logic [15:0] m [256]; initial for (int i=0;i<256;i++) m[i] = 16'(i*i+3); always_ff @(posedge clk) q <= m[a]; endmodule
