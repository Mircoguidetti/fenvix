module sc6(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 32; wire [7:0] z0 = 32; function automatic int g0(int x); return x; endfunction wire [30:0] v0 = {31{1'b1}}; assign o0 = v0[P0 +: 33];
 localparam int P1 = 92; wire [7:0] z1 = 92; function automatic int g1(int x); return x; endfunction wire [99:0] v1 = {100{1'b1}}; always_comb begin o1 = 0; for (int j = 0; j < 3; j++) o1 = o1 ^ (v1[z1 + j +: 8] << j); end
 localparam int P2 = 24; wire [7:0] z2 = 24; function automatic int g2(int x); return x; endfunction logic [39:0] v2; always_comb begin v2 = '1; v2[7:0] = a[7:0]; end function automatic logic [39:0] f2(input logic [39:0] x, input [7:0] q); return x[q +: 33]; endfunction assign o2 = f2(v2, (P2 + zero));
 localparam int P3 = 20; wire [7:0] z3 = 20; function automatic int g3(int x); return x; endfunction logic [39:0] v3; always_ff @(posedge clk) v3 <= {v3, a[7:0]}; assign o3 = {v3[(P3 + zero) +: 40], a[2:0]} >> 1;
 localparam int P4 = 0; wire [7:0] z4 = 0; function automatic int g4(int x); return x; endfunction wire [30:0] v4 = {31{1'b1}}; always_comb begin o4 = 0; for (int j = 0; j < 3; j++) o4 = o4 ^ (v4[z4 + j +: 33] << j); end
 localparam int P5 = 62; wire [7:0] z5 = 62; function automatic int g5(int x); return x; endfunction wire [63:0] v5 = {4{a}}; always_comb begin automatic logic [7:0] q = (P5 + zero); o5 = v5[q +: 33]; if (c) begin q = q - 1; o5 = v5[q +: 33] + 1; end end
endmodule
