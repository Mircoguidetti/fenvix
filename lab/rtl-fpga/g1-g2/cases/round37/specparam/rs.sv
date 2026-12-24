// a specparam: with --public-flat-rw Verilator 5.054 writes C++ that does not compile, for the chip in any bench
module rs(input logic clk, input logic [3:0] d, output logic [3:0] q);
  specparam TD = 3;
  initial q = 4'd9;
  always @(posedge clk) q <= d;
endmodule
