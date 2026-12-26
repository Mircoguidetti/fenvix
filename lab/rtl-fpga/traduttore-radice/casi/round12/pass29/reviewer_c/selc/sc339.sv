module sc339(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 32; wire [7:0] z0 = 32; function automatic int g0(int x); return x; endfunction wire [32:0] v0 = {33{1'b1}}; always_comb begin automatic logic [7:0] q = g0(32); o0 = v0[q +: 3]; if (c) begin q = q - 1; o0 = v0[q +: 3] + 1; end end
 localparam int P1 = 0; wire [7:0] z1 = 0; function automatic int g1(int x); return x; endfunction wire [30:0] v1 = 31'h5a5a5a5a5; assign o1 = {v1[P1 +: 40], a[2:0]} >> 1;
 localparam int P2 = 98; wire [7:0] z2 = 98; function automatic int g2(int x); return x; endfunction wire [99:0] v2 = {100{1'b1}}; function automatic logic [39:0] f2(input logic [99:0] x, input [7:0] q); return x[q +: 1]; endfunction assign o2 = f2(v2, P2);
 localparam int P3 = 63; wire [7:0] z3 = 63; function automatic int g3(int x); return x; endfunction wire [64:0] v3 = 65'h5a5a5a5a5; always_comb begin automatic logic [7:0] q = z3; o3 = v3[q +: 8]; if (c) begin q = q - 1; o3 = v3[q +: 8] + 1; end end
 localparam int P4 = 130; wire [7:0] z4 = 130; function automatic int g4(int x); return x; endfunction wire [129:0] v4 = {4{a}}; always_comb begin o4 = 0; for (int j = 0; j < 3; j++) o4 = o4 ^ (v4[130 + j +: 40] << j); end
 localparam int P5 = 31; wire [7:0] z5 = 31; function automatic int g5(int x); return x; endfunction wire [30:0] v5 = 31'h5a5a5a5a5; assign o5 = v5[(P5 + zero) +: 8];
endmodule
