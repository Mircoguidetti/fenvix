module sc321(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 32; wire [7:0] z0 = 32; function automatic int g0(int x); return x; endfunction logic [63:0] v0; always_ff @(posedge clk) v0 <= {v0, a[7:0]}; always_comb begin o0 = 0; for (int j = 0; j < 3; j++) o0 = o0 ^ (v0[g0(32) + j +: 33] << j); end
 localparam int P1 = 64; wire [7:0] z1 = 64; function automatic int g1(int x); return x; endfunction wire [64:0] v1 = 65'h5a5a5a5a5; always_comb begin o1 = 0; for (int j = 0; j < 3; j++) o1 = o1 ^ (v1[(P1 + zero) + j +: 3] << j); end
 localparam int P2 = 99; wire [7:0] z2 = 99; function automatic int g2(int x); return x; endfunction logic [99:0] v2; always_comb begin v2 = '1; v2[7:0] = a[7:0]; end always_comb begin o2 = 0; for (int j = 0; j < 3; j++) o2 = o2 ^ (v2[z2 + j +: 3] << j); end
 localparam int P3 = 0; wire [7:0] z3 = 0; function automatic int g3(int x); return x; endfunction wire [7:0] v3 = {4{a}}; assign o3 = v3[P3 +: 33];
 localparam int P4 = 31; wire [7:0] z4 = 31; function automatic int g4(int x); return x; endfunction logic [39:0] v4; always_comb begin v4 = '1; v4[7:0] = a[7:0]; end function automatic logic [39:0] f4(input logic [39:0] x, input [7:0] q); return x[q +: 8]; endfunction assign o4 = f4(v4, z4);
 localparam int P5 = 31; wire [7:0] z5 = 31; function automatic int g5(int x); return x; endfunction wire [63:0] v5 = {4{a}}; assign o5 = {v5[(P5 + zero) +: 33], a[2:0]} >> 1;
endmodule
