module sc143(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 32; wire [7:0] z0 = 32; function automatic int g0(int x); return x; endfunction wire [32:0] v0 = {4{a}}; assign o0 = v0[P0];
 localparam int P1 = 0; wire [7:0] z1 = 0; function automatic int g1(int x); return x; endfunction wire [30:0] v1 = {4{a}}; assign o1 = v1[g1(0) +: 33];
 localparam int P2 = 32; wire [7:0] z2 = 32; function automatic int g2(int x); return x; endfunction wire [30:0] v2 = 31'h5a5a5a5a5; always_ff @(posedge clk) o2 <= c ? v2[P2 +: 40] : a;
 localparam int P3 = 98; wire [7:0] z3 = 98; function automatic int g3(int x); return x; endfunction logic [99:0] v3; always_ff @(posedge clk) v3 <= {v3, a[7:0]}; always_ff @(posedge clk) o3 <= c ? v3[z3 +: 33] : a;
 localparam int P4 = 96; wire [7:0] z4 = 96; function automatic int g4(int x); return x; endfunction logic [99:0] v4; always_ff @(posedge clk) v4 <= {v4, a[7:0]}; assign o4 = v4[P4 +: 3];
 localparam int P5 = 64; wire [7:0] z5 = 64; function automatic int g5(int x); return x; endfunction wire [64:0] v5 = 65'h5a5a5a5a5; assign o5 = {v5[P5 +: 3], a[2:0]} >> 1;
endmodule
