module sc373(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 6; wire [7:0] z0 = 6; function automatic int g0(int x); return x; endfunction wire [7:0] v0 = {4{a}}; assign o0 = {v0[P0], a[2:0]} >> 1;
 localparam int P1 = 31; wire [7:0] z1 = 31; function automatic int g1(int x); return x; endfunction wire [64:0] v1 = 65'h5a5a5a5a5; always_comb begin o1 = 0; for (int j = 0; j < 3; j++) o1 = o1 ^ (v1[z1 + j +: 33] << j); end
 localparam int P2 = 30; wire [7:0] z2 = 30; function automatic int g2(int x); return x; endfunction logic [30:0] v2; always_ff @(posedge clk) v2 <= {v2, a[7:0]}; function automatic logic [39:0] f2(input logic [30:0] x, input [7:0] q); return x[q +: 8]; endfunction assign o2 = f2(v2, (P2 + zero));
 localparam int P3 = 6; wire [7:0] z3 = 6; function automatic int g3(int x); return x; endfunction wire [7:0] v3 = {4{a}}; always_ff @(posedge clk) o3 <= c ? v3[P3] : a;
 localparam int P4 = 64; wire [7:0] z4 = 64; function automatic int g4(int x); return x; endfunction wire [64:0] v4 = {4{a}}; function automatic logic [39:0] f4(input logic [64:0] x, input [7:0] q); return x[q +: 1]; endfunction assign o4 = f4(v4, z4);
 localparam int P5 = 64; wire [7:0] z5 = 64; function automatic int g5(int x); return x; endfunction logic [64:0] v5; always_ff @(posedge clk) v5 <= {v5, a[7:0]}; assign o5 = {v5[g5(64) +: 33], a[2:0]} >> 1;
endmodule
