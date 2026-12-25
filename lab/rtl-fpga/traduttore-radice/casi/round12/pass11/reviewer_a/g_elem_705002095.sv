module g_elem_705002095(input clk, input [69:0] a, b, input [7:0] c, input [2:0] i, j, output logic [69:0] y [3], output logic [69:0] z, output logic [7:0] n);
 logic [69:0] m [3]; logic [69:0] g [3]; logic [69:0] t;
 always_ff @(posedge clk) begin t = b; m = '{default: '0}; m[0][((0 * 3 + 1) % 70)] = ^m[0]; for (int q = 0; q < 3; q++) begin m[((j + q) % 3)][10 +: 1] = 1'(b); end for (int q = 0; q < 70; q++) begin t = m[(q % 3)] + a; if (a[0]) begin m[1] = b; if (^m[(i % 3)]) begin m[(q % 3)][2] = ^m[1] ^ c[0]; m[(i % 3)][(c % 70)] = ~m[1][(c % 70)]; end else begin m[0][(c % 70)] = i > j ^ m[((j + q) % 3)] != 0; end end  end for (int q = 0; q < 3; q++) begin for (int s = 0; s < 3; s++) begin m[((j + s) % 3)][(c % 70)] = ~m[(i % 3)][((s * 3 + 1) % 70)]; end end z <= t; g <= m; y <= m; end
 assign n = 8'(g[i % 3]);
endmodule
