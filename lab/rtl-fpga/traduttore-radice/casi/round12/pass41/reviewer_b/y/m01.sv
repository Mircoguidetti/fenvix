module m01(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 always_comb begin y = 0; z = 0; for (int k=0;k<2;k++) begin automatic logic [7:0] u [4]; for (int i=0;i<4;i++) u[i] = a[8*i +: 8] >> k; if (s[k]) begin if (en) continue; end else begin if (p[k]) continue; end u[q] = u[p] + 1; y += u[q]; z ^= u[p]; end end
endmodule
