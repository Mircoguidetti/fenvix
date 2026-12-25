module s5(input clk, c, d, input [3:0] a, output logic [3:0] y, z);
  always_ff @(posedge clk iff c, posedge clk iff d) y <= y + a;
  wire [1:0] k = {2{clk}}; always_ff @(posedge k[0] iff c, posedge k[1] iff d) z <= z + a;
endmodule
