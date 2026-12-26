module sc378(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 0; wire [7:0] z0 = 0; function automatic int g0(int x); return x; endfunction wire [7:0] v0 = 8'h5a5a5a5a5; always_comb begin automatic logic [7:0] q = P0; o0 = v0[q +: 8]; if (c) begin q = q - 1; o0 = v0[q +: 8] + 1; end end
 localparam int P1 = 99; wire [7:0] z1 = 99; function automatic int g1(int x); return x; endfunction wire [99:0] v1 = {4{a}}; always_ff @(posedge clk) o1 <= c ? v1[P1 +: 33] : a;
 localparam int P2 = 0; wire [7:0] z2 = 0; function automatic int g2(int x); return x; endfunction wire [30:0] v2 = {31{1'b1}}; always_comb begin o2 = 0; for (int j = 0; j < 3; j++) o2 = o2 ^ (v2[P2 + j +: 40] << j); end
 localparam int P3 = 31; wire [7:0] z3 = 31; function automatic int g3(int x); return x; endfunction wire [63:0] v3 = 64'h5a5a5a5a5; always_comb begin o3 = 0; for (int j = 0; j < 3; j++) o3 = o3 ^ (v3[g3(31) + j +: 33] << j); end
 localparam int P4 = 32; wire [7:0] z4 = 32; function automatic int g4(int x); return x; endfunction logic [32:0] v4; always_comb begin v4 = '1; v4[7:0] = a[7:0]; end assign o4 = {v4[g4(32) +: 3], a[2:0]} >> 1;
 localparam int P5 = 98; wire [7:0] z5 = 98; function automatic int g5(int x); return x; endfunction wire [99:0] v5 = {100{1'b1}}; assign o5 = v5[z5 +: 33];
endmodule
