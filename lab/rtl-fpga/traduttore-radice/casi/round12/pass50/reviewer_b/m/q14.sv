module q14(input logic clk, rst, input logic [7:0] d, output logic [7:0] y);
  logic [7:0] r [4]; always_ff @(posedge clk) foreach (r[i]) if (rst) r[i] <= '0; else r[i] <= i == 0 ? d : r[i-1]; always_comb begin y = 0; foreach (r[i]) y ^= r[i] << i; end
endmodule
