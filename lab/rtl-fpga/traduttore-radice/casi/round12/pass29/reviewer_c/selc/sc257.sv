module sc257(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 63; wire [7:0] z0 = 63; function automatic int g0(int x); return x; endfunction logic [64:0] v0; always_ff @(posedge clk) v0 <= {v0, a[7:0]}; assign o0 = {v0[g0(63) +: 33], a[2:0]} >> 1;
 localparam int P1 = 129; wire [7:0] z1 = 129; function automatic int g1(int x); return x; endfunction logic [129:0] v1; always_comb begin v1 = '1; v1[7:0] = a[7:0]; end always_comb begin automatic logic [7:0] q = P1; o1 = v1[q +: 3]; if (c) begin q = q - 1; o1 = v1[q +: 3] + 1; end end
 localparam int P2 = 61; wire [7:0] z2 = 61; function automatic int g2(int x); return x; endfunction wire [99:0] v2 = {4{a}}; always_comb begin automatic logic [7:0] q = z2; o2 = v2[q +: 40]; if (c) begin q = q - 1; o2 = v2[q +: 40] + 1; end end
 localparam int P3 = 98; wire [7:0] z3 = 98; function automatic int g3(int x); return x; endfunction wire [99:0] v3 = {100{1'b1}}; assign o3 = v3[g3(98) +: 3];
 localparam int P4 = 6; wire [7:0] z4 = 6; function automatic int g4(int x); return x; endfunction wire [7:0] v4 = {8{1'b1}}; always_comb begin o4 = 0; for (int j = 0; j < 3; j++) o4 = o4 ^ (v4[P4 + j +: 33] << j); end
 localparam int P5 = 32; wire [7:0] z5 = 32; function automatic int g5(int x); return x; endfunction wire [32:0] v5 = {4{a}}; assign o5 = v5[P5 +: 33];
endmodule
