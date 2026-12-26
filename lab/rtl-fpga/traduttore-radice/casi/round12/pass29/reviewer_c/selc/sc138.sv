module sc138(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 32; wire [7:0] z0 = 32; function automatic int g0(int x); return x; endfunction logic [39:0] v0; always_ff @(posedge clk) v0 <= {v0, a[7:0]}; assign o0 = {v0[P0 +: 33], a[2:0]} >> 1;
 localparam int P1 = 62; wire [7:0] z1 = 62; function automatic int g1(int x); return x; endfunction wire [63:0] v1 = {4{a}}; assign o1 = v1[62 +: 3];
 localparam int P2 = 63; wire [7:0] z2 = 63; function automatic int g2(int x); return x; endfunction wire [64:0] v2 = 65'h5a5a5a5a5; function automatic logic [39:0] f2(input logic [64:0] x, input [7:0] q); return x[q +: 3]; endfunction assign o2 = f2(v2, g2(63));
 localparam int P3 = 31; wire [7:0] z3 = 31; function automatic int g3(int x); return x; endfunction logic [32:0] v3; always_ff @(posedge clk) v3 <= {v3, a[7:0]}; always_comb begin automatic logic [7:0] q = P3; o3 = v3[q +: 3]; if (c) begin q = q - 1; o3 = v3[q +: 3] + 1; end end
 localparam int P4 = 64; wire [7:0] z4 = 64; function automatic int g4(int x); return x; endfunction wire [64:0] v4 = {4{a}}; assign o4 = {v4[z4 +: 3], a[2:0]} >> 1;
 localparam int P5 = 71; wire [7:0] z5 = 71; function automatic int g5(int x); return x; endfunction wire [69:0] v5 = 70'h5a5a5a5a5; assign o5 = {v5[(P5 + zero) +: 3], a[2:0]} >> 1;
endmodule
