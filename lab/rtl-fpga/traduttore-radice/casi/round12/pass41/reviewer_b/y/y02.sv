module y02(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 always_comb begin if (en) for (int i=0;i<4;i++) t[i] = a[8*i +: 8]; else if (s[0]) for (int i=0;i<4;i++) t[i] = b[8*i +: 8]; else t = '{default:0}; t[p] = t[q] + 1; y = t[s]; z = t[1]; end
endmodule
