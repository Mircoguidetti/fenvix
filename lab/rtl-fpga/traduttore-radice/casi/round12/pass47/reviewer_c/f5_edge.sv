module f5_edge (input logic clk, input logic [7:0] d, output logic [7:0] q);
  always_ff @(posedge clk) q <= q + d;
endmodule
