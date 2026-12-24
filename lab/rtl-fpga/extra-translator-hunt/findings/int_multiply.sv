// Silent error 4. The product of two memory elements of 16 bits compared with a constant.
// check.py says "0 differenze", because it compiles the C++ of Verilator with g++ -O0. With
// the options that Verilator itself gives to a customer (-Os) the answer changes: in C++ the
// product is an `int` that overflows, and g++ may take for granted that it is never negative.
module int_multiply(input logic clk, input logic i, input logic [15:0] a, output logic q);
  logic [15:0] m [0:1];
  always_ff @(posedge clk) m[i] <= a;
  assign q = m[0] * m[1] >= 32'h8000_0000;
endmodule
