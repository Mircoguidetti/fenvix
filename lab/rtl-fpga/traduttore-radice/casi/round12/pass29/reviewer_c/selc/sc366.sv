module sc366(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 29; wire [7:0] z0 = 29; function automatic int g0(int x); return x; endfunction wire [30:0] v0 = {4{a}}; always_comb begin o0 = 0; for (int j = 0; j < 3; j++) o0 = o0 ^ (v0[g0(29) + j +: 33] << j); end
 localparam int P1 = 63; wire [7:0] z1 = 63; function automatic int g1(int x); return x; endfunction wire [69:0] v1 = {70{1'b1}}; always_comb begin o1 = 0; for (int j = 0; j < 3; j++) o1 = o1 ^ (v1[P1 + j +: 8] << j); end
 localparam int P2 = 98; wire [7:0] z2 = 98; function automatic int g2(int x); return x; endfunction wire [99:0] v2 = {100{1'b1}}; always_ff @(posedge clk) o2 <= c ? v2[P2 +: 40] : a;
 localparam int P3 = 38; wire [7:0] z3 = 38; function automatic int g3(int x); return x; endfunction logic [39:0] v3; always_comb begin v3 = '1; v3[7:0] = a[7:0]; end function automatic logic [39:0] f3(input logic [39:0] x, input [7:0] q); return x[q +: 3]; endfunction assign o3 = f3(v3, P3);
 localparam int P4 = 27; wire [7:0] z4 = 27; function automatic int g4(int x); return x; endfunction wire [30:0] v4 = 31'h5a5a5a5a5; assign o4 = v4[P4 +: 3];
 localparam int P5 = 32; wire [7:0] z5 = 32; function automatic int g5(int x); return x; endfunction logic [64:0] v5; always_ff @(posedge clk) v5 <= {v5, a[7:0]}; function automatic logic [39:0] f5(input logic [64:0] x, input [7:0] q); return x[q +: 33]; endfunction assign o5 = f5(v5, P5);
endmodule
