module sc5(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 60; wire [7:0] z0 = 60; function automatic int g0(int x); return x; endfunction wire [63:0] v0 = {64{1'b1}}; assign o0 = v0[60 +: 8];
 localparam int P1 = 6; wire [7:0] z1 = 6; function automatic int g1(int x); return x; endfunction logic [7:0] v1; always_ff @(posedge clk) v1 <= {v1, a[7:0]}; assign o1 = v1[6 +: 3];
 localparam int P2 = 68; wire [7:0] z2 = 68; function automatic int g2(int x); return x; endfunction logic [69:0] v2; always_comb begin v2 = '1; v2[7:0] = a[7:0]; end function automatic logic [39:0] f2(input logic [69:0] x, input [7:0] q); return x[q +: 40]; endfunction assign o2 = f2(v2, P2);
 localparam int P3 = 41; wire [7:0] z3 = 41; function automatic int g3(int x); return x; endfunction wire [39:0] v3 = {4{a}}; assign o3 = v3[41 +: 33];
 localparam int P4 = 0; wire [7:0] z4 = 0; function automatic int g4(int x); return x; endfunction wire [30:0] v4 = {4{a}}; function automatic logic [39:0] f4(input logic [30:0] x, input [7:0] q); return x[q +: 3]; endfunction assign o4 = f4(v4, P4);
 localparam int P5 = 8; wire [7:0] z5 = 8; function automatic int g5(int x); return x; endfunction wire [7:0] v5 = {4{a}}; always_ff @(posedge clk) o5 <= c ? v5[P5 +: 3] : a;
endmodule
