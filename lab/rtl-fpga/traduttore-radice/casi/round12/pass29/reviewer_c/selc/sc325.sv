module sc325(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 128; wire [7:0] z0 = 128; function automatic int g0(int x); return x; endfunction wire [129:0] v0 = {130{1'b1}}; always_ff @(posedge clk) o0 <= c ? v0[P0 +: 3] : a;
 localparam int P1 = 40; wire [7:0] z1 = 40; function automatic int g1(int x); return x; endfunction logic [39:0] v1; always_comb begin v1 = '1; v1[7:0] = a[7:0]; end always_comb begin automatic logic [7:0] q = P1; o1 = v1[q +: 3]; if (c) begin q = q - 1; o1 = v1[q +: 3] + 1; end end
 localparam int P2 = 6; wire [7:0] z2 = 6; function automatic int g2(int x); return x; endfunction wire [7:0] v2 = {4{a}}; assign o2 = {v2[g2(6)], a[2:0]} >> 1;
 localparam int P3 = 32; wire [7:0] z3 = 32; function automatic int g3(int x); return x; endfunction wire [39:0] v3 = {4{a}}; function automatic logic [39:0] f3(input logic [39:0] x, input [7:0] q); return x[q +: 33]; endfunction assign o3 = f3(v3, P3);
 localparam int P4 = 99; wire [7:0] z4 = 99; function automatic int g4(int x); return x; endfunction logic [99:0] v4; always_ff @(posedge clk) v4 <= {v4, a[7:0]}; always_comb begin o4 = 0; for (int j = 0; j < 3; j++) o4 = o4 ^ (v4[P4 + j +: 3] << j); end
 localparam int P5 = 64; wire [7:0] z5 = 64; function automatic int g5(int x); return x; endfunction wire [64:0] v5 = {65{1'b1}}; always_ff @(posedge clk) o5 <= c ? v5[P5 +: 40] : a;
endmodule
