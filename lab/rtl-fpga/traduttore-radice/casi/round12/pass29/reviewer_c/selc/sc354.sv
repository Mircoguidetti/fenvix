module sc354(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 38; wire [7:0] z0 = 38; function automatic int g0(int x); return x; endfunction wire [39:0] v0 = {40{1'b1}}; assign o0 = v0[(P0 + zero) +: 3];
 localparam int P1 = 9; wire [7:0] z1 = 9; function automatic int g1(int x); return x; endfunction wire [7:0] v1 = {4{a}}; always_comb begin automatic logic [7:0] q = (P1 + zero); o1 = v1[q +: 1]; if (c) begin q = q - 1; o1 = v1[q +: 1] + 1; end end
 localparam int P2 = 31; wire [7:0] z2 = 31; function automatic int g2(int x); return x; endfunction logic [69:0] v2; always_ff @(posedge clk) v2 <= {v2, a[7:0]}; always_comb begin o2 = 0; for (int j = 0; j < 3; j++) o2 = o2 ^ (v2[z2 + j +: 40] << j); end
 localparam int P3 = 101; wire [7:0] z3 = 101; function automatic int g3(int x); return x; endfunction logic [99:0] v3; always_comb begin v3 = '1; v3[7:0] = a[7:0]; end always_comb begin automatic logic [7:0] q = P3; o3 = v3[q +: 3]; if (c) begin q = q - 1; o3 = v3[q +: 3] + 1; end end
 localparam int P4 = 64; wire [7:0] z4 = 64; function automatic int g4(int x); return x; endfunction wire [64:0] v4 = 65'h5a5a5a5a5; assign o4 = {v4[P4 +: 40], a[2:0]} >> 1;
 localparam int P5 = 96; wire [7:0] z5 = 96; function automatic int g5(int x); return x; endfunction logic [99:0] v5; always_comb begin v5 = '1; v5[7:0] = a[7:0]; end assign o5 = {v5[P5 +: 8], a[2:0]} >> 1;
endmodule
