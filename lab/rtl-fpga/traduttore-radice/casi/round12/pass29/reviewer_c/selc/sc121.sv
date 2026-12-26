module sc121(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 27; wire [7:0] z0 = 27; function automatic int g0(int x); return x; endfunction wire [30:0] v0 = {4{a}}; assign o0 = {v0[g0(27) +: 3], a[2:0]} >> 1;
 localparam int P1 = 34; wire [7:0] z1 = 34; function automatic int g1(int x); return x; endfunction wire [32:0] v1 = {4{a}}; always_comb begin o1 = 0; for (int j = 0; j < 3; j++) o1 = o1 ^ (v1[(P1 + zero) + j +: 8] << j); end
 localparam int P2 = 0; wire [7:0] z2 = 0; function automatic int g2(int x); return x; endfunction wire [7:0] v2 = {4{a}}; always_comb begin o2 = 0; for (int j = 0; j < 3; j++) o2 = o2 ^ (v2[P2 + j +: 40] << j); end
 localparam int P3 = 64; wire [7:0] z3 = 64; function automatic int g3(int x); return x; endfunction logic [69:0] v3; always_comb begin v3 = '1; v3[7:0] = a[7:0]; end assign o3 = v3[P3 +: 8];
 localparam int P4 = 61; wire [7:0] z4 = 61; function automatic int g4(int x); return x; endfunction wire [64:0] v4 = {65{1'b1}}; assign o4 = v4[z4 +: 3];
 localparam int P5 = 64; wire [7:0] z5 = 64; function automatic int g5(int x); return x; endfunction wire [69:0] v5 = {4{a}}; always_ff @(posedge clk) o5 <= c ? v5[(P5 + zero) +: 40] : a;
endmodule
