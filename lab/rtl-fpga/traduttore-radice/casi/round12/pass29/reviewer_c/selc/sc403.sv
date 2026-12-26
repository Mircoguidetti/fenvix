module sc403(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 0; wire [7:0] z0 = 0; function automatic int g0(int x); return x; endfunction wire [39:0] v0 = {40{1'b1}}; always_ff @(posedge clk) o0 <= c ? v0[P0 +: 40] : a;
 localparam int P1 = 99; wire [7:0] z1 = 99; function automatic int g1(int x); return x; endfunction logic [99:0] v1; always_comb begin v1 = '1; v1[7:0] = a[7:0]; end always_comb begin automatic logic [7:0] q = 99; o1 = v1[q +: 3]; if (c) begin q = q - 1; o1 = v1[q +: 3] + 1; end end
 localparam int P2 = 33; wire [7:0] z2 = 33; function automatic int g2(int x); return x; endfunction wire [64:0] v2 = {65{1'b1}}; always_ff @(posedge clk) o2 <= c ? v2[(P2 + zero) +: 33] : a;
 localparam int P3 = 31; wire [7:0] z3 = 31; function automatic int g3(int x); return x; endfunction wire [32:0] v3 = 33'h5a5a5a5a5; assign o3 = v3[P3 +: 3];
 localparam int P4 = 69; wire [7:0] z4 = 69; function automatic int g4(int x); return x; endfunction wire [69:0] v4 = 70'h5a5a5a5a5; always_comb begin o4 = 0; for (int j = 0; j < 3; j++) o4 = o4 ^ (v4[g4(69) + j +: 33] << j); end
 localparam int P5 = 40; wire [7:0] z5 = 40; function automatic int g5(int x); return x; endfunction logic [39:0] v5; always_ff @(posedge clk) v5 <= {v5, a[7:0]}; function automatic logic [39:0] f5(input logic [39:0] x, input [7:0] q); return x[q +: 1]; endfunction assign o5 = f5(v5, z5);
endmodule
