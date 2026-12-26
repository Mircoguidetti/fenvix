module sc409(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 128; wire [7:0] z0 = 128; function automatic int g0(int x); return x; endfunction wire [129:0] v0 = {4{a}}; always_comb begin o0 = 0; for (int j = 0; j < 3; j++) o0 = o0 ^ (v0[g0(128) + j +: 40] << j); end
 localparam int P1 = 31; wire [7:0] z1 = 31; function automatic int g1(int x); return x; endfunction logic [30:0] v1; always_comb begin v1 = '1; v1[7:0] = a[7:0]; end assign o1 = {v1[P1 +: 33], a[2:0]} >> 1;
 localparam int P2 = 70; wire [7:0] z2 = 70; function automatic int g2(int x); return x; endfunction logic [69:0] v2; always_ff @(posedge clk) v2 <= {v2, a[7:0]}; assign o2 = {v2[P2 +: 3], a[2:0]} >> 1;
 localparam int P3 = 32; wire [7:0] z3 = 32; function automatic int g3(int x); return x; endfunction wire [32:0] v3 = 33'h5a5a5a5a5; assign o3 = v3[P3 +: 3];
 localparam int P4 = 8; wire [7:0] z4 = 8; function automatic int g4(int x); return x; endfunction wire [7:0] v4 = {4{a}}; function automatic logic [39:0] f4(input logic [7:0] x, input [7:0] q); return x[q +: 8]; endfunction assign o4 = f4(v4, z4);
 localparam int P5 = 32; wire [7:0] z5 = 32; function automatic int g5(int x); return x; endfunction logic [63:0] v5; always_comb begin v5 = '1; v5[7:0] = a[7:0]; end always_ff @(posedge clk) o5 <= c ? v5[P5 +: 33] : a;
endmodule
