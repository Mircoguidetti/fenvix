module sc308(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 29; wire [7:0] z0 = 29; function automatic int g0(int x); return x; endfunction logic [32:0] v0; always_ff @(posedge clk) v0 <= {v0, a[7:0]}; assign o0 = {v0[z0 +: 3], a[2:0]} >> 1;
 localparam int P1 = 60; wire [7:0] z1 = 60; function automatic int g1(int x); return x; endfunction logic [63:0] v1; always_ff @(posedge clk) v1 <= {v1, a[7:0]}; always_comb begin o1 = 0; for (int j = 0; j < 3; j++) o1 = o1 ^ (v1[(P1 + zero) + j +: 3] << j); end
 localparam int P2 = 63; wire [7:0] z2 = 63; function automatic int g2(int x); return x; endfunction wire [69:0] v2 = {4{a}}; function automatic logic [39:0] f2(input logic [69:0] x, input [7:0] q); return x[q +: 8]; endfunction assign o2 = f2(v2, g2(63));
 localparam int P3 = 30; wire [7:0] z3 = 30; function automatic int g3(int x); return x; endfunction wire [30:0] v3 = 31'h5a5a5a5a5; always_comb begin automatic logic [7:0] q = P3; o3 = v3[q +: 1]; if (c) begin q = q - 1; o3 = v3[q +: 1] + 1; end end
 localparam int P4 = 98; wire [7:0] z4 = 98; function automatic int g4(int x); return x; endfunction wire [99:0] v4 = 100'h5a5a5a5a5; always_ff @(posedge clk) o4 <= c ? v4[g4(98)] : a;
 localparam int P5 = 99; wire [7:0] z5 = 99; function automatic int g5(int x); return x; endfunction logic [99:0] v5; always_ff @(posedge clk) v5 <= {v5, a[7:0]}; always_ff @(posedge clk) o5 <= c ? v5[99 +: 40] : a;
endmodule
