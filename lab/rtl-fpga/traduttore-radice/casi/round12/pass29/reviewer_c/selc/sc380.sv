module sc380(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 24; wire [7:0] z0 = 24; function automatic int g0(int x); return x; endfunction logic [32:0] v0; always_comb begin v0 = '1; v0[7:0] = a[7:0]; end assign o0 = v0[24 +: 8];
 localparam int P1 = 20; wire [7:0] z1 = 20; function automatic int g1(int x); return x; endfunction logic [39:0] v1; always_ff @(posedge clk) v1 <= {v1, a[7:0]}; always_comb begin automatic logic [7:0] q = 20; o1 = v1[q +: 40]; if (c) begin q = q - 1; o1 = v1[q +: 40] + 1; end end
 localparam int P2 = 65; wire [7:0] z2 = 65; function automatic int g2(int x); return x; endfunction logic [63:0] v2; always_comb begin v2 = '1; v2[7:0] = a[7:0]; end assign o2 = {v2[g2(65) +: 33], a[2:0]} >> 1;
 localparam int P3 = 13; wire [7:0] z3 = 13; function automatic int g3(int x); return x; endfunction wire [32:0] v3 = {4{a}}; assign o3 = v3[g3(13) +: 40];
 localparam int P4 = 38; wire [7:0] z4 = 38; function automatic int g4(int x); return x; endfunction wire [69:0] v4 = {4{a}}; always_comb begin o4 = 0; for (int j = 0; j < 3; j++) o4 = o4 ^ (v4[P4 + j +: 33] << j); end
 localparam int P5 = 30; wire [7:0] z5 = 30; function automatic int g5(int x); return x; endfunction logic [30:0] v5; always_ff @(posedge clk) v5 <= {v5, a[7:0]}; always_comb begin o5 = 0; for (int j = 0; j < 3; j++) o5 = o5 ^ (v5[P5 + j +: 1] << j); end
endmodule
