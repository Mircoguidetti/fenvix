module sc235(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 64; wire [7:0] z0 = 64; function automatic int g0(int x); return x; endfunction wire [64:0] v0 = {4{a}}; function automatic logic [39:0] f0(input logic [64:0] x, input [7:0] q); return x[q +: 40]; endfunction assign o0 = f0(v0, P0);
 localparam int P1 = 1; wire [7:0] z1 = 1; function automatic int g1(int x); return x; endfunction wire [7:0] v1 = {8{1'b1}}; function automatic logic [39:0] f1(input logic [7:0] x, input [7:0] q); return x[q +: 8]; endfunction assign o1 = f1(v1, P1);
 localparam int P2 = 98; wire [7:0] z2 = 98; function automatic int g2(int x); return x; endfunction logic [99:0] v2; always_ff @(posedge clk) v2 <= {v2, a[7:0]}; always_ff @(posedge clk) o2 <= c ? v2[98 +: 3] : a;
 localparam int P3 = 99; wire [7:0] z3 = 99; function automatic int g3(int x); return x; endfunction wire [99:0] v3 = {100{1'b1}}; always_ff @(posedge clk) o3 <= c ? v3[P3 +: 3] : a;
 localparam int P4 = 80; wire [7:0] z4 = 80; function automatic int g4(int x); return x; endfunction wire [99:0] v4 = 100'h5a5a5a5a5; always_comb begin o4 = 0; for (int j = 0; j < 3; j++) o4 = o4 ^ (v4[P4 + j +: 40] << j); end
 localparam int P5 = 62; wire [7:0] z5 = 62; function automatic int g5(int x); return x; endfunction wire [63:0] v5 = {64{1'b1}}; assign o5 = {v5[P5], a[2:0]} >> 1;
endmodule
