module ll_shift_mem(input clk, input [7:0] d, output logic [7:0] q);
  logic [7:0] m [0:99];
  always_ff @(posedge clk) begin for (int i = 1; i < 100; i++) m[i] <= m[i - 1]; m[0] <= d; end assign q = m[99] ^ m[50];
endmodule
