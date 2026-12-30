module w03(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 always_comb begin for (int i=0;i<4;i++) begin t[i] = {b[4*i +: 4], a[4*i +: 4]}; end t[p] = t[q] + 1; y = t[s]; z = t[1]; end
endmodule
