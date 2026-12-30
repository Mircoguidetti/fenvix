module q08(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 logic [3:0] rk [4]; always_comb begin for (int i=0;i<4;i++) begin rk[i] = 0; for (int j=0;j<4;j++) if (a[8*j +: 8] < a[8*i +: 8] || (a[8*j +: 8] == a[8*i +: 8] && j < i)) rk[i]++; end for (int i=0;i<4;i++) t[rk[i][1:0]] = a[8*i +: 8]; y = t[s]; z = t[0]; end
endmodule
