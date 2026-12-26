//C clk=2,cc=4@1
module b15(input clk, input cc, input [7:0] a, output logic [7:0] o);
 logic [2:0] k; genvar g; generate for (g = 0; g < 3; g++) begin : G logic l; always_latch if (!(g == 0 ? cc : k[g-1])) l = a[g]; assign k[g] = l & cc; end endgenerate
 always_ff @(posedge k[2]) o <= o + 1;
endmodule
