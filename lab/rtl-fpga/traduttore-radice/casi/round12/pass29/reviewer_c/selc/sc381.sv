module sc381(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 99; wire [7:0] z0 = 99; function automatic int g0(int x); return x; endfunction wire [99:0] v0 = {4{a}}; always_ff @(posedge clk) o0 <= c ? v0[P0 +: 33] : a;
 localparam int P1 = 41; wire [7:0] z1 = 41; function automatic int g1(int x); return x; endfunction wire [39:0] v1 = {4{a}}; always_comb begin automatic logic [7:0] q = 41; o1 = v1[q +: 40]; if (c) begin q = q - 1; o1 = v1[q +: 40] + 1; end end
 localparam int P2 = 40; wire [7:0] z2 = 40; function automatic int g2(int x); return x; endfunction wire [39:0] v2 = {40{1'b1}}; assign o2 = {v2[P2 +: 33], a[2:0]} >> 1;
 localparam int P3 = 69; wire [7:0] z3 = 69; function automatic int g3(int x); return x; endfunction logic [69:0] v3; always_ff @(posedge clk) v3 <= {v3, a[7:0]}; always_comb begin automatic logic [7:0] q = 69; o3 = v3[q +: 3]; if (c) begin q = q - 1; o3 = v3[q +: 3] + 1; end end
 localparam int P4 = 32; wire [7:0] z4 = 32; function automatic int g4(int x); return x; endfunction wire [32:0] v4 = 33'h5a5a5a5a5; always_comb begin o4 = 0; for (int j = 0; j < 3; j++) o4 = o4 ^ (v4[g4(32) + j +: 33] << j); end
 localparam int P5 = 70; wire [7:0] z5 = 70; function automatic int g5(int x); return x; endfunction wire [69:0] v5 = {4{a}}; always_comb begin automatic logic [7:0] q = 70; o5 = v5[q +: 1]; if (c) begin q = q - 1; o5 = v5[q +: 1] + 1; end end
endmodule
