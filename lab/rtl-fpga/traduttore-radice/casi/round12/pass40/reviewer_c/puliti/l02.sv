module l02 (input logic clk, input logic signed [34:0] x, y, z, output logic [67:0] p);
  always_ff @(posedge clk) p <= 68'(x) + (68'(y) << 2) + (68'(z) << 4);
endmodule
