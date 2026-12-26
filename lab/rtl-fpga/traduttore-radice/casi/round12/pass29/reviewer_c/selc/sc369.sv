module sc369(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 65; wire [7:0] z0 = 65; function automatic int g0(int x); return x; endfunction logic [64:0] v0; always_comb begin v0 = '1; v0[7:0] = a[7:0]; end function automatic logic [39:0] f0(input logic [64:0] x, input [7:0] q); return x[q +: 8]; endfunction assign o0 = f0(v0, P0);
 localparam int P1 = 69; wire [7:0] z1 = 69; function automatic int g1(int x); return x; endfunction wire [69:0] v1 = {70{1'b1}}; assign o1 = v1[g1(69) +: 3];
 localparam int P2 = 128; wire [7:0] z2 = 128; function automatic int g2(int x); return x; endfunction logic [129:0] v2; always_ff @(posedge clk) v2 <= {v2, a[7:0]}; assign o2 = v2[128 +: 33];
 localparam int P3 = 64; wire [7:0] z3 = 64; function automatic int g3(int x); return x; endfunction wire [64:0] v3 = 65'h5a5a5a5a5; always_comb begin automatic logic [7:0] q = g3(64); o3 = v3[q +: 1]; if (c) begin q = q - 1; o3 = v3[q +: 1] + 1; end end
 localparam int P4 = 64; wire [7:0] z4 = 64; function automatic int g4(int x); return x; endfunction wire [64:0] v4 = 65'h5a5a5a5a5; assign o4 = v4[P4 +: 40];
 localparam int P5 = 127; wire [7:0] z5 = 127; function automatic int g5(int x); return x; endfunction wire [129:0] v5 = 130'h5a5a5a5a5; always_comb begin o5 = 0; for (int j = 0; j < 3; j++) o5 = o5 ^ (v5[127 + j +: 3] << j); end
endmodule
