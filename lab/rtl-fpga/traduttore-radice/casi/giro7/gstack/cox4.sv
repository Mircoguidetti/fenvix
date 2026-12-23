module cox4(input logic clk, input logic [7:0] d, output logic [7:0] q, output logic zz);
  localparam A = 0 ** -1; generate if (A < 2) assign q = d + 1; else assign q = d - 1; endgenerate
  always_ff @(posedge clk) zz <= ~zz;
endmodule
