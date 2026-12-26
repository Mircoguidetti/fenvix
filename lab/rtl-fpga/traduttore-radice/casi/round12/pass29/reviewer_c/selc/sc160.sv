module sc160(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 0; wire [7:0] z0 = 0; function automatic int g0(int x); return x; endfunction wire [30:0] v0 = 31'h5a5a5a5a5; assign o0 = {v0[P0 +: 40], a[2:0]} >> 1;
 localparam int P1 = 64; wire [7:0] z1 = 64; function automatic int g1(int x); return x; endfunction logic [64:0] v1; always_comb begin v1 = '1; v1[7:0] = a[7:0]; end always_comb begin automatic logic [7:0] q = P1; o1 = v1[q +: 40]; if (c) begin q = q - 1; o1 = v1[q +: 40] + 1; end end
 localparam int P2 = 69; wire [7:0] z2 = 69; function automatic int g2(int x); return x; endfunction logic [69:0] v2; always_ff @(posedge clk) v2 <= {v2, a[7:0]}; always_ff @(posedge clk) o2 <= c ? v2[P2 +: 33] : a;
 localparam int P3 = 7; wire [7:0] z3 = 7; function automatic int g3(int x); return x; endfunction wire [7:0] v3 = 8'h5a5a5a5a5; assign o3 = {v3[7 +: 3], a[2:0]} >> 1;
 localparam int P4 = 66; wire [7:0] z4 = 66; function automatic int g4(int x); return x; endfunction logic [64:0] v4; always_ff @(posedge clk) v4 <= {v4, a[7:0]}; always_comb begin automatic logic [7:0] q = z4; o4 = v4[q +: 33]; if (c) begin q = q - 1; o4 = v4[q +: 33] + 1; end end
 localparam int P5 = 41; wire [7:0] z5 = 41; function automatic int g5(int x); return x; endfunction wire [39:0] v5 = {4{a}}; always_comb begin automatic logic [7:0] q = 41; o5 = v5[q +: 1]; if (c) begin q = q - 1; o5 = v5[q +: 1] + 1; end end
endmodule
