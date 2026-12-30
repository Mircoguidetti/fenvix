module q06(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 logic [7:0] c [4], n [4]; always_ff @(posedge clk) c <= n; always_comb begin n = c; for (int i=0;i<4;i++) begin n[i][0] = a[i]; if (n[i][7:4] == b[3:0]) n[(i+1)%4][7:4] = n[i][3:0]; end n[p][3:0] = n[q][7:4]; y = c[s]; z = n[0]; end
endmodule
