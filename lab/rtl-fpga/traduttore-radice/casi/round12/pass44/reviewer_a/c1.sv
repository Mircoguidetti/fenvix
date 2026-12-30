module c1(input [7:0] a, b, input [3:0] v, output [3:0] y, z, u, output logic [3:0] w, output logic [3:0][7:0] s);
 for (genvar i=0;i<4;i++) begin assign y[i] = (2'(i) == 3) ? a[i] : b[i]; assign z[i] = (2'(i) < 2) ? a[i] : b[i]; assign u[i] = v[2'(i)]; end
 always_comb for (int i=0;i<4;i++) begin w[i] = 2'(i) > 1; s[i] = 8'(2'(i)) + a; end
endmodule
