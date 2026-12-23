module q(input logic clk, input logic [3:0] x, output logic [3:0] o0);
  logic [3:0] k = 4'd0;
  always_ff @(posedge clk) k <= x;
  assign o0 = k;
`ifdef VERILATOR
  always_ff @(posedge clk) $c("(void)0;");
`endif
endmodule
