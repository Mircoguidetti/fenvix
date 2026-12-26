module sc178(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 0; wire [7:0] z0 = 0; function automatic int g0(int x); return x; endfunction wire [30:0] v0 = {4{a}}; always_comb begin automatic logic [7:0] q = z0; o0 = v0[q +: 40]; if (c) begin q = q - 1; o0 = v0[q +: 40] + 1; end end
 localparam int P1 = 93; wire [7:0] z1 = 93; function automatic int g1(int x); return x; endfunction wire [99:0] v1 = {100{1'b1}}; assign o1 = v1[93 +: 8];
 localparam int P2 = 131; wire [7:0] z2 = 131; function automatic int g2(int x); return x; endfunction wire [129:0] v2 = 130'h5a5a5a5a5; assign o2 = v2[P2 +: 3];
 localparam int P3 = 89; wire [7:0] z3 = 89; function automatic int g3(int x); return x; endfunction wire [129:0] v3 = 130'h5a5a5a5a5; function automatic logic [39:0] f3(input logic [129:0] x, input [7:0] q); return x[q +: 40]; endfunction assign o3 = f3(v3, P3);
 localparam int P4 = 34; wire [7:0] z4 = 34; function automatic int g4(int x); return x; endfunction logic [32:0] v4; always_ff @(posedge clk) v4 <= {v4, a[7:0]}; always_comb begin automatic logic [7:0] q = 34; o4 = v4[q +: 1]; if (c) begin q = q - 1; o4 = v4[q +: 1] + 1; end end
 localparam int P5 = 31; wire [7:0] z5 = 31; function automatic int g5(int x); return x; endfunction wire [30:0] v5 = 31'h5a5a5a5a5; always_ff @(posedge clk) o5 <= c ? v5[g5(31)] : a;
endmodule
