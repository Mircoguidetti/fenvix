module sc102(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 0; wire [7:0] z0 = 0; function automatic int g0(int x); return x; endfunction wire [32:0] v0 = {4{a}}; always_comb begin automatic logic [7:0] q = g0(0); o0 = v0[q +: 40]; if (c) begin q = q - 1; o0 = v0[q +: 40] + 1; end end
 localparam int P1 = 34; wire [7:0] z1 = 34; function automatic int g1(int x); return x; endfunction logic [32:0] v1; always_comb begin v1 = '1; v1[7:0] = a[7:0]; end assign o1 = {v1[34 +: 33], a[2:0]} >> 1;
 localparam int P2 = 0; wire [7:0] z2 = 0; function automatic int g2(int x); return x; endfunction logic [7:0] v2; always_comb begin v2 = '1; v2[7:0] = a[7:0]; end assign o2 = {v2[(P2 + zero) +: 40], a[2:0]} >> 1;
 localparam int P3 = 32; wire [7:0] z3 = 32; function automatic int g3(int x); return x; endfunction wire [32:0] v3 = {4{a}}; assign o3 = v3[g3(32) +: 33];
 localparam int P4 = 31; wire [7:0] z4 = 31; function automatic int g4(int x); return x; endfunction logic [30:0] v4; always_comb begin v4 = '1; v4[7:0] = a[7:0]; end always_comb begin o4 = 0; for (int j = 0; j < 3; j++) o4 = o4 ^ (v4[g4(31) + j +: 1] << j); end
 localparam int P5 = 129; wire [7:0] z5 = 129; function automatic int g5(int x); return x; endfunction logic [129:0] v5; always_comb begin v5 = '1; v5[7:0] = a[7:0]; end always_comb begin o5 = 0; for (int j = 0; j < 3; j++) o5 = o5 ^ (v5[P5 + j +: 3] << j); end
endmodule
