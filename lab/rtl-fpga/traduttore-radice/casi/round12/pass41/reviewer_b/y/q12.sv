module q12(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 always_comb begin foreach (t[i]) begin t[i] = 8'hff; if (en) t[i][i] = 1'b0; t[i][7 -: 2] = p; end for (int i=0;i<3;i++) {t[i+1], t[i]} = {t[i], t[i+1]} + 16'(q); y = t[s]; z = t[3]; end
endmodule
