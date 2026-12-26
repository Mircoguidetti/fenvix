module sc200(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 7; wire [7:0] z0 = 7; function automatic int g0(int x); return x; endfunction wire [7:0] v0 = {4{a}}; always_ff @(posedge clk) o0 <= c ? v0[g0(7) +: 3] : a;
 localparam int P1 = 0; wire [7:0] z1 = 0; function automatic int g1(int x); return x; endfunction wire [7:0] v1 = {8{1'b1}}; always_ff @(posedge clk) o1 <= c ? v1[0 +: 33] : a;
 localparam int P2 = 100; wire [7:0] z2 = 100; function automatic int g2(int x); return x; endfunction wire [99:0] v2 = {4{a}}; function automatic logic [39:0] f2(input logic [99:0] x, input [7:0] q); return x[q +: 33]; endfunction assign o2 = f2(v2, (P2 + zero));
 localparam int P3 = 31; wire [7:0] z3 = 31; function automatic int g3(int x); return x; endfunction wire [63:0] v3 = {64{1'b1}}; always_comb begin o3 = 0; for (int j = 0; j < 3; j++) o3 = o3 ^ (v3[31 + j +: 33] << j); end
 localparam int P4 = 41; wire [7:0] z4 = 41; function automatic int g4(int x); return x; endfunction wire [39:0] v4 = {40{1'b1}}; assign o4 = v4[(P4 + zero) +: 33];
 localparam int P5 = 32; wire [7:0] z5 = 32; function automatic int g5(int x); return x; endfunction wire [32:0] v5 = {4{a}}; always_comb begin o5 = 0; for (int j = 0; j < 3; j++) o5 = o5 ^ (v5[P5 + j +: 33] << j); end
endmodule
