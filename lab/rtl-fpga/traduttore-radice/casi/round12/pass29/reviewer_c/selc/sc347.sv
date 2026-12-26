module sc347(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 64; wire [7:0] z0 = 64; function automatic int g0(int x); return x; endfunction logic [64:0] v0; always_ff @(posedge clk) v0 <= {v0, a[7:0]}; assign o0 = v0[64 +: 40];
 localparam int P1 = 41; wire [7:0] z1 = 41; function automatic int g1(int x); return x; endfunction wire [39:0] v1 = {4{a}}; function automatic logic [39:0] f1(input logic [39:0] x, input [7:0] q); return x[q +: 8]; endfunction assign o1 = f1(v1, 41);
 localparam int P2 = 6; wire [7:0] z2 = 6; function automatic int g2(int x); return x; endfunction wire [7:0] v2 = {8{1'b1}}; always_ff @(posedge clk) o2 <= c ? v2[(P2 + zero)] : a;
 localparam int P3 = 99; wire [7:0] z3 = 99; function automatic int g3(int x); return x; endfunction wire [99:0] v3 = {4{a}}; assign o3 = {v3[P3 +: 3], a[2:0]} >> 1;
 localparam int P4 = 54; wire [7:0] z4 = 54; function automatic int g4(int x); return x; endfunction wire [69:0] v4 = 70'h5a5a5a5a5; always_comb begin automatic logic [7:0] q = 54; o4 = v4[q +: 33]; if (c) begin q = q - 1; o4 = v4[q +: 33] + 1; end end
 localparam int P5 = 65; wire [7:0] z5 = 65; function automatic int g5(int x); return x; endfunction logic [63:0] v5; always_ff @(posedge clk) v5 <= {v5, a[7:0]}; always_comb begin o5 = 0; for (int j = 0; j < 3; j++) o5 = o5 ^ (v5[z5 + j +: 40] << j); end
endmodule
