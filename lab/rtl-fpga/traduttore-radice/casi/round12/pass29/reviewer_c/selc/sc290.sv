module sc290(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 128; wire [7:0] z0 = 128; function automatic int g0(int x); return x; endfunction logic [129:0] v0; always_comb begin v0 = '1; v0[7:0] = a[7:0]; end assign o0 = v0[P0 +: 8];
 localparam int P1 = 32; wire [7:0] z1 = 32; function automatic int g1(int x); return x; endfunction wire [39:0] v1 = {40{1'b1}}; function automatic logic [39:0] f1(input logic [39:0] x, input [7:0] q); return x[q +: 1]; endfunction assign o1 = f1(v1, P1);
 localparam int P2 = 97; wire [7:0] z2 = 97; function automatic int g2(int x); return x; endfunction wire [129:0] v2 = 130'h5a5a5a5a5; always_ff @(posedge clk) o2 <= c ? v2[P2 +: 33] : a;
 localparam int P3 = 34; wire [7:0] z3 = 34; function automatic int g3(int x); return x; endfunction wire [32:0] v3 = {4{a}}; assign o3 = {v3[g3(34) +: 33], a[2:0]} >> 1;
 localparam int P4 = 69; wire [7:0] z4 = 69; function automatic int g4(int x); return x; endfunction logic [69:0] v4; always_ff @(posedge clk) v4 <= {v4, a[7:0]}; always_ff @(posedge clk) o4 <= c ? v4[(P4 + zero) +: 3] : a;
 localparam int P5 = 24; wire [7:0] z5 = 24; function automatic int g5(int x); return x; endfunction wire [63:0] v5 = {4{a}}; function automatic logic [39:0] f5(input logic [63:0] x, input [7:0] q); return x[q +: 40]; endfunction assign o5 = f5(v5, z5);
endmodule
