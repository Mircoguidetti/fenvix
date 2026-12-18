import "DPI-C" function int fnx_passo(input int n);
module g(input logic clk, output logic [31:0] q);
  always_ff @(posedge clk) q <= fnx_passo(1);
endmodule
