module sc137(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 27; wire [7:0] z0 = 27; function automatic int g0(int x); return x; endfunction logic [30:0] v0; always_ff @(posedge clk) v0 <= {v0, a[7:0]}; assign o0 = v0[P0 +: 3];
 localparam int P1 = 99; wire [7:0] z1 = 99; function automatic int g1(int x); return x; endfunction wire [99:0] v1 = 100'h5a5a5a5a5; always_ff @(posedge clk) o1 <= c ? v1[g1(99) +: 8] : a;
 localparam int P2 = 64; wire [7:0] z2 = 64; function automatic int g2(int x); return x; endfunction wire [69:0] v2 = {4{a}}; assign o2 = {v2[64 +: 40], a[2:0]} >> 1;
 localparam int P3 = 129; wire [7:0] z3 = 129; function automatic int g3(int x); return x; endfunction logic [129:0] v3; always_comb begin v3 = '1; v3[7:0] = a[7:0]; end always_comb begin automatic logic [7:0] q = P3; o3 = v3[q +: 8]; if (c) begin q = q - 1; o3 = v3[q +: 8] + 1; end end
 localparam int P4 = 0; wire [7:0] z4 = 0; function automatic int g4(int x); return x; endfunction wire [32:0] v4 = {4{a}}; assign o4 = v4[z4 +: 33];
 localparam int P5 = 67; wire [7:0] z5 = 67; function automatic int g5(int x); return x; endfunction logic [99:0] v5; always_ff @(posedge clk) v5 <= {v5, a[7:0]}; function automatic logic [39:0] f5(input logic [99:0] x, input [7:0] q); return x[q +: 33]; endfunction assign o5 = f5(v5, (P5 + zero));
endmodule
