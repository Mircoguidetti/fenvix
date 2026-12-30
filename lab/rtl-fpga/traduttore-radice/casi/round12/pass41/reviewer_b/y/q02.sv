module q02(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 logic [3:0][7:0] k, r; always_ff @(posedge clk) r <= k; always_comb begin k = r; for (int i=0;i<4;i++) if (a[i]) k[i] = k[i] + 1; if (en) k[p] = k[q] ^ b[7:0]; for (int i=1;i<4;i++) if (k[i] < k[i-1]) k[i] = k[i-1]; y = k[s]; z = '0; end
endmodule
