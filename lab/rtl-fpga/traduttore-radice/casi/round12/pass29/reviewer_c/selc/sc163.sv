module sc163(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 128; wire [7:0] z0 = 128; function automatic int g0(int x); return x; endfunction logic [129:0] v0; always_comb begin v0 = '1; v0[7:0] = a[7:0]; end always_comb begin o0 = 0; for (int j = 0; j < 3; j++) o0 = o0 ^ (v0[P0 + j +: 40] << j); end
 localparam int P1 = 61; wire [7:0] z1 = 61; function automatic int g1(int x); return x; endfunction wire [63:0] v1 = {4{a}}; assign o1 = v1[z1 +: 3];
 localparam int P2 = 32; wire [7:0] z2 = 32; function automatic int g2(int x); return x; endfunction wire [32:0] v2 = {33{1'b1}}; assign o2 = v2[z2 +: 3];
 localparam int P3 = 0; wire [7:0] z3 = 0; function automatic int g3(int x); return x; endfunction logic [7:0] v3; always_comb begin v3 = '1; v3[7:0] = a[7:0]; end assign o3 = {v3[P3], a[2:0]} >> 1;
 localparam int P4 = 128; wire [7:0] z4 = 128; function automatic int g4(int x); return x; endfunction wire [129:0] v4 = {4{a}}; assign o4 = {v4[z4 +: 8], a[2:0]} >> 1;
 localparam int P5 = 32; wire [7:0] z5 = 32; function automatic int g5(int x); return x; endfunction logic [32:0] v5; always_ff @(posedge clk) v5 <= {v5, a[7:0]}; always_comb begin o5 = 0; for (int j = 0; j < 3; j++) o5 = o5 ^ (v5[32 + j +: 1] << j); end
endmodule
