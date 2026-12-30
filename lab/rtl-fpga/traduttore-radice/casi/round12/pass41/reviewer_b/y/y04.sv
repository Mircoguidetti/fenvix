module y04(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 always_comb begin for (int i=0;i<2;i++) t[i] = a[8*i +: 8]; for (int i=2;i<4;i++) if (en) t[i] = b[7:0]; else t[i] = a[7:0]; t[p] = t[p] ^ t[q]; y = t[s]; z = t[3]; end
endmodule
