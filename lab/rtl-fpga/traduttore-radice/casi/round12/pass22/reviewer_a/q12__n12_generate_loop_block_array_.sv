// n12 generate loop block array, hier ref in earlier index
module t(input [7:0] a, output logic [7:0] g, h); for (genvar i = 0; i < 8; i++) begin : b logic c; if (i == 0) assign c = a[0]; else assign c = b[i-1].c ^ a[i]; assign g[i] = c; end always_comb begin h[0] = a[0]; for (int i = 1; i < 8; i++) h[i] = h[i-1] ^ a[i]; end endmodule
