module ung4_m #(parameter P = 3)(input logic [7:0] d, output logic [7:0] q); assign q = d + 8'($bits(P)); endmodule
module ung4(input logic clk, input logic [7:0] d, output logic [7:0] q, r, output logic zz);
  ung4_m #(.P('1)) u(d, q); ung4_m #('0) v(d, r);
  always_ff @(posedge clk) zz <= ~zz;
endmodule
