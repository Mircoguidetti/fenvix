module sc193(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 98; wire [7:0] z0 = 98; function automatic int g0(int x); return x; endfunction logic [129:0] v0; always_ff @(posedge clk) v0 <= {v0, a[7:0]}; always_ff @(posedge clk) o0 <= c ? v0[g0(98) +: 33] : a;
 localparam int P1 = 129; wire [7:0] z1 = 129; function automatic int g1(int x); return x; endfunction logic [129:0] v1; always_ff @(posedge clk) v1 <= {v1, a[7:0]}; always_comb begin o1 = 0; for (int j = 0; j < 3; j++) o1 = o1 ^ (v1[P1 + j +: 3] << j); end
 localparam int P2 = 130; wire [7:0] z2 = 130; function automatic int g2(int x); return x; endfunction wire [129:0] v2 = {4{a}}; assign o2 = {v2[130 +: 40], a[2:0]} >> 1;
 localparam int P3 = 122; wire [7:0] z3 = 122; function automatic int g3(int x); return x; endfunction logic [129:0] v3; always_comb begin v3 = '1; v3[7:0] = a[7:0]; end assign o3 = {v3[z3 +: 8], a[2:0]} >> 1;
 localparam int P4 = 41; wire [7:0] z4 = 41; function automatic int g4(int x); return x; endfunction wire [39:0] v4 = {4{a}}; always_comb begin o4 = 0; for (int j = 0; j < 3; j++) o4 = o4 ^ (v4[z4 + j +: 3] << j); end
 localparam int P5 = 64; wire [7:0] z5 = 64; function automatic int g5(int x); return x; endfunction logic [64:0] v5; always_comb begin v5 = '1; v5[7:0] = a[7:0]; end function automatic logic [39:0] f5(input logic [64:0] x, input [7:0] q); return x[q +: 1]; endfunction assign o5 = f5(v5, (P5 + zero));
endmodule
