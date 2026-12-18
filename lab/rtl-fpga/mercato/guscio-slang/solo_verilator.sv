module g(input logic clk, output logic [7:0] q /*verilator public_flat_rw*/);
  always_ff @(posedge clk) q <= $c("valore()");
endmodule
