import "DPI-C" function int fnx_passo(input int n);
import "DPI-C" function int fnx_leggi(input int n);
module g(input logic clk, output logic [31:0] q, output logic [31:0] r);
  always_ff @(posedge clk) q <= fnx_passo(1);
  always_ff @(posedge clk) r <= fnx_leggi(2) + $c("extra()");
endmodule
