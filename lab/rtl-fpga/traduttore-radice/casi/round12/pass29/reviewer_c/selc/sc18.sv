module sc18(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 32; wire [7:0] z0 = 32; function automatic int g0(int x); return x; endfunction logic [32:0] v0; always_ff @(posedge clk) v0 <= {v0, a[7:0]}; assign o0 = v0[P0];
 localparam int P1 = 68; wire [7:0] z1 = 68; function automatic int g1(int x); return x; endfunction wire [99:0] v1 = 100'h5a5a5a5a5; always_comb begin o1 = 0; for (int j = 0; j < 3; j++) o1 = o1 ^ (v1[z1 + j +: 33] << j); end
 localparam int P2 = 65; wire [7:0] z2 = 65; function automatic int g2(int x); return x; endfunction wire [63:0] v2 = {64{1'b1}}; assign o2 = {v2[z2 +: 3], a[2:0]} >> 1;
 localparam int P3 = 31; wire [7:0] z3 = 31; function automatic int g3(int x); return x; endfunction wire [32:0] v3 = {4{a}}; always_comb begin automatic logic [7:0] q = P3; o3 = v3[q +: 3]; if (c) begin q = q - 1; o3 = v3[q +: 3] + 1; end end
 localparam int P4 = 45; wire [7:0] z4 = 45; function automatic int g4(int x); return x; endfunction wire [64:0] v4 = {4{a}}; always_comb begin o4 = 0; for (int j = 0; j < 3; j++) o4 = o4 ^ (v4[(P4 + zero) + j +: 40] << j); end
 localparam int P5 = 41; wire [7:0] z5 = 41; function automatic int g5(int x); return x; endfunction wire [39:0] v5 = {40{1'b1}}; always_comb begin o5 = 0; for (int j = 0; j < 3; j++) o5 = o5 ^ (v5[z5 + j +: 8] << j); end
endmodule
