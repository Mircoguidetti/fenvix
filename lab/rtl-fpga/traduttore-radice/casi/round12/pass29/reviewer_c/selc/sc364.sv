module sc364(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 0; wire [7:0] z0 = 0; function automatic int g0(int x); return x; endfunction wire [7:0] v0 = {8{1'b1}}; assign o0 = v0[P0];
 localparam int P1 = 63; wire [7:0] z1 = 63; function automatic int g1(int x); return x; endfunction logic [64:0] v1; always_comb begin v1 = '1; v1[7:0] = a[7:0]; end always_comb begin automatic logic [7:0] q = (P1 + zero); o1 = v1[q +: 3]; if (c) begin q = q - 1; o1 = v1[q +: 3] + 1; end end
 localparam int P2 = 39; wire [7:0] z2 = 39; function automatic int g2(int x); return x; endfunction logic [39:0] v2; always_ff @(posedge clk) v2 <= {v2, a[7:0]}; function automatic logic [39:0] f2(input logic [39:0] x, input [7:0] q); return x[q +: 3]; endfunction assign o2 = f2(v2, P2);
 localparam int P3 = 33; wire [7:0] z3 = 33; function automatic int g3(int x); return x; endfunction wire [32:0] v3 = 33'h5a5a5a5a5; assign o3 = {v3[33], a[2:0]} >> 1;
 localparam int P4 = 33; wire [7:0] z4 = 33; function automatic int g4(int x); return x; endfunction wire [64:0] v4 = {4{a}}; function automatic logic [39:0] f4(input logic [64:0] x, input [7:0] q); return x[q +: 33]; endfunction assign o4 = f4(v4, (P4 + zero));
 localparam int P5 = 30; wire [7:0] z5 = 30; function automatic int g5(int x); return x; endfunction wire [63:0] v5 = {4{a}}; always_ff @(posedge clk) o5 <= c ? v5[g5(30) +: 33] : a;
endmodule
