module sc327(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 0; wire [7:0] z0 = 0; function automatic int g0(int x); return x; endfunction logic [7:0] v0; always_ff @(posedge clk) v0 <= {v0, a[7:0]}; always_comb begin automatic logic [7:0] q = (P0 + zero); o0 = v0[q +: 40]; if (c) begin q = q - 1; o0 = v0[q +: 40] + 1; end end
 localparam int P1 = 33; wire [7:0] z1 = 33; function automatic int g1(int x); return x; endfunction wire [32:0] v1 = 33'h5a5a5a5a5; assign o1 = v1[(P1 + zero) +: 3];
 localparam int P2 = 29; wire [7:0] z2 = 29; function automatic int g2(int x); return x; endfunction wire [30:0] v2 = {31{1'b1}}; assign o2 = v2[P2 +: 3];
 localparam int P3 = 8; wire [7:0] z3 = 8; function automatic int g3(int x); return x; endfunction wire [7:0] v3 = {8{1'b1}}; always_comb begin o3 = 0; for (int j = 0; j < 3; j++) o3 = o3 ^ (v3[P3 + j +: 1] << j); end
 localparam int P4 = 63; wire [7:0] z4 = 63; function automatic int g4(int x); return x; endfunction wire [63:0] v4 = 64'h5a5a5a5a5; always_comb begin automatic logic [7:0] q = P4; o4 = v4[q +: 1]; if (c) begin q = q - 1; o4 = v4[q +: 1] + 1; end end
 localparam int P5 = 69; wire [7:0] z5 = 69; function automatic int g5(int x); return x; endfunction wire [69:0] v5 = 70'h5a5a5a5a5; always_comb begin automatic logic [7:0] q = g5(69); o5 = v5[q +: 3]; if (c) begin q = q - 1; o5 = v5[q +: 3] + 1; end end
endmodule
