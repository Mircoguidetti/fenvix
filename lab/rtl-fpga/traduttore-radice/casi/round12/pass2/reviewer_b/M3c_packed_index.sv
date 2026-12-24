//clk M3c clk=2
module M3c(input clk, input [1:0] i, input [7:0] d, output logic [3:0][7:0] q, output [7:0] z);
  always_ff @(posedge clk) q[i] <= d;
  assign z = q[i];
endmodule
