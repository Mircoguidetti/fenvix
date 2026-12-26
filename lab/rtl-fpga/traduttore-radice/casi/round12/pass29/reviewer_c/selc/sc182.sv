module sc182(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 100; wire [7:0] z0 = 100; function automatic int g0(int x); return x; endfunction wire [99:0] v0 = {4{a}}; always_ff @(posedge clk) o0 <= c ? v0[z0 +: 8] : a;
 localparam int P1 = 65; wire [7:0] z1 = 65; function automatic int g1(int x); return x; endfunction wire [63:0] v1 = {64{1'b1}}; assign o1 = {v1[(P1 + zero)], a[2:0]} >> 1;
 localparam int P2 = 98; wire [7:0] z2 = 98; function automatic int g2(int x); return x; endfunction wire [99:0] v2 = {100{1'b1}}; always_ff @(posedge clk) o2 <= c ? v2[P2 +: 8] : a;
 localparam int P3 = 8; wire [7:0] z3 = 8; function automatic int g3(int x); return x; endfunction logic [7:0] v3; always_comb begin v3 = '1; v3[7:0] = a[7:0]; end always_comb begin automatic logic [7:0] q = (P3 + zero); o3 = v3[q +: 1]; if (c) begin q = q - 1; o3 = v3[q +: 1] + 1; end end
 localparam int P4 = 33; wire [7:0] z4 = 33; function automatic int g4(int x); return x; endfunction logic [32:0] v4; always_comb begin v4 = '1; v4[7:0] = a[7:0]; end function automatic logic [39:0] f4(input logic [32:0] x, input [7:0] q); return x[q +: 40]; endfunction assign o4 = f4(v4, (P4 + zero));
 localparam int P5 = 32; wire [7:0] z5 = 32; function automatic int g5(int x); return x; endfunction wire [39:0] v5 = {4{a}}; assign o5 = {v5[g5(32) +: 40], a[2:0]} >> 1;
endmodule
