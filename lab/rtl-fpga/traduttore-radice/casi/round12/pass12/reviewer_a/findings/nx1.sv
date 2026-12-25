module nx1(input clk, input [7:0] a, b, output logic [7:0] y, z, output logic [7:0] w);
 logic [7:0] n, m; wire [7:0] u = n ^ b; wire [7:0] u2 = m + n;
 always_comb begin n = a; m = u; y = m; n = b; z = u2; m = n + 1; end
 logic [7:0] k; wire [7:0] kk = k + 1; always_comb begin k = a; for (int i=0;i<3;i++) k = kk ^ b; w = k; end
endmodule
