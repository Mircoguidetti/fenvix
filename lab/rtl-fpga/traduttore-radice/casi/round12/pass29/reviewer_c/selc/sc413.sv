module sc413(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 98; wire [7:0] z0 = 98; function automatic int g0(int x); return x; endfunction logic [99:0] v0; always_comb begin v0 = '1; v0[7:0] = a[7:0]; end always_comb begin automatic logic [7:0] q = (P0 + zero); o0 = v0[q +: 3]; if (c) begin q = q - 1; o0 = v0[q +: 3] + 1; end end
 localparam int P1 = 63; wire [7:0] z1 = 63; function automatic int g1(int x); return x; endfunction wire [63:0] v1 = {4{a}}; always_comb begin o1 = 0; for (int j = 0; j < 3; j++) o1 = o1 ^ (v1[z1 + j +: 3] << j); end
 localparam int P2 = 64; wire [7:0] z2 = 64; function automatic int g2(int x); return x; endfunction wire [63:0] v2 = 64'h5a5a5a5a5; always_ff @(posedge clk) o2 <= c ? v2[z2] : a;
 localparam int P3 = 63; wire [7:0] z3 = 63; function automatic int g3(int x); return x; endfunction wire [64:0] v3 = 65'h5a5a5a5a5; always_ff @(posedge clk) o3 <= c ? v3[P3 +: 40] : a;
 localparam int P4 = 57; wire [7:0] z4 = 57; function automatic int g4(int x); return x; endfunction logic [63:0] v4; always_ff @(posedge clk) v4 <= {v4, a[7:0]}; function automatic logic [39:0] f4(input logic [63:0] x, input [7:0] q); return x[q +: 8]; endfunction assign o4 = f4(v4, z4);
 localparam int P5 = 92; wire [7:0] z5 = 92; function automatic int g5(int x); return x; endfunction wire [99:0] v5 = 100'h5a5a5a5a5; assign o5 = v5[z5 +: 8];
endmodule
