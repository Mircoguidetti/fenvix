module ung2_m #(parameter P = 3)(input logic [7:0] d, output logic [7:0] q); if (P == 1) assign q = d + 1; else assign q = d - 1; endmodule
module ung2(input logic clk, input logic [7:0] d, output logic [7:0] q, output logic zz);
  ung2_m #(.P('1)) u(d, q);
  always_ff @(posedge clk) zz <= ~zz;
endmodule
