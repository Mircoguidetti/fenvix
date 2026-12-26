module sc185(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 29; wire [7:0] z0 = 29; function automatic int g0(int x); return x; endfunction logic [30:0] v0; always_ff @(posedge clk) v0 <= {v0, a[7:0]}; always_comb begin o0 = 0; for (int j = 0; j < 3; j++) o0 = o0 ^ (v0[g0(29) + j +: 3] << j); end
 localparam int P1 = 68; wire [7:0] z1 = 68; function automatic int g1(int x); return x; endfunction wire [99:0] v1 = {100{1'b1}}; assign o1 = v1[g1(68) +: 33];
 localparam int P2 = 48; wire [7:0] z2 = 48; function automatic int g2(int x); return x; endfunction wire [63:0] v2 = {64{1'b1}}; assign o2 = v2[(P2 + zero) +: 33];
 localparam int P3 = 66; wire [7:0] z3 = 66; function automatic int g3(int x); return x; endfunction logic [69:0] v3; always_comb begin v3 = '1; v3[7:0] = a[7:0]; end always_comb begin o3 = 0; for (int j = 0; j < 3; j++) o3 = o3 ^ (v3[z3 + j +: 8] << j); end
 localparam int P4 = 0; wire [7:0] z4 = 0; function automatic int g4(int x); return x; endfunction logic [32:0] v4; always_ff @(posedge clk) v4 <= {v4, a[7:0]}; assign o4 = v4[g4(0) +: 40];
 localparam int P5 = 29; wire [7:0] z5 = 29; function automatic int g5(int x); return x; endfunction logic [30:0] v5; always_comb begin v5 = '1; v5[7:0] = a[7:0]; end always_comb begin o5 = 0; for (int j = 0; j < 3; j++) o5 = o5 ^ (v5[P5 + j +: 3] << j); end
endmodule
