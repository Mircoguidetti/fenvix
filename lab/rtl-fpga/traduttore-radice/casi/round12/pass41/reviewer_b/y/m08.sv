module m08(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 logic [7:0] n [4]; always_comb begin n[0] = a[7:0]; n[1] = a[15:8]; n[2] = '0; n[3][7:1] = b[7:1]; n[3][0] = en; if (n[p] > n[q]) n[p] = n[q]; y = n[s]; z = n[3]; end
endmodule
