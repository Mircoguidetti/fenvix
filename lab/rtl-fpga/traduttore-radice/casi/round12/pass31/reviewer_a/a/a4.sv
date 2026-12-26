module t(input clk, input [3:0] start = 9, output logic [3:0] q);
  logic [3:0] r = start;
  always_ff @(posedge clk) r <= r + 1;
  assign q = r;
endmodule
