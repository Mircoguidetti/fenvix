module sc3(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 20; wire [7:0] z0 = 20; function automatic int g0(int x); return x; endfunction wire [39:0] v0 = {4{a}}; assign o0 = {v0[z0 +: 40], a[2:0]} >> 1;
 localparam int P1 = 98; wire [7:0] z1 = 98; function automatic int g1(int x); return x; endfunction logic [99:0] v1; always_comb begin v1 = '1; v1[7:0] = a[7:0]; end always_comb begin o1 = 0; for (int j = 0; j < 3; j++) o1 = o1 ^ (v1[P1 + j +: 40] << j); end
 localparam int P2 = 64; wire [7:0] z2 = 64; function automatic int g2(int x); return x; endfunction wire [63:0] v2 = {4{a}}; always_comb begin o2 = 0; for (int j = 0; j < 3; j++) o2 = o2 ^ (v2[(P2 + zero) + j +: 40] << j); end
 localparam int P3 = 128; wire [7:0] z3 = 128; function automatic int g3(int x); return x; endfunction wire [129:0] v3 = 130'h5a5a5a5a5; assign o3 = v3[(P3 + zero) +: 40];
 localparam int P4 = 39; wire [7:0] z4 = 39; function automatic int g4(int x); return x; endfunction wire [39:0] v4 = 40'h5a5a5a5a5; function automatic logic [39:0] f4(input logic [39:0] x, input [7:0] q); return x[q +: 3]; endfunction assign o4 = f4(v4, (P4 + zero));
 localparam int P5 = 30; wire [7:0] z5 = 30; function automatic int g5(int x); return x; endfunction logic [30:0] v5; always_ff @(posedge clk) v5 <= {v5, a[7:0]}; always_ff @(posedge clk) o5 <= c ? v5[P5 +: 3] : a;
endmodule
