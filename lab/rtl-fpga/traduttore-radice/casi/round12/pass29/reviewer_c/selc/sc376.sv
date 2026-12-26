module sc376(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 71; wire [7:0] z0 = 71; function automatic int g0(int x); return x; endfunction wire [69:0] v0 = {4{a}}; assign o0 = {v0[(P0 + zero) +: 33], a[2:0]} >> 1;
 localparam int P1 = 0; wire [7:0] z1 = 0; function automatic int g1(int x); return x; endfunction wire [30:0] v1 = {4{a}}; function automatic logic [39:0] f1(input logic [30:0] x, input [7:0] q); return x[q +: 33]; endfunction assign o1 = f1(v1, g1(0));
 localparam int P2 = 93; wire [7:0] z2 = 93; function automatic int g2(int x); return x; endfunction logic [99:0] v2; always_ff @(posedge clk) v2 <= {v2, a[7:0]}; assign o2 = {v2[(P2 + zero) +: 8], a[2:0]} >> 1;
 localparam int P3 = 0; wire [7:0] z3 = 0; function automatic int g3(int x); return x; endfunction wire [7:0] v3 = {8{1'b1}}; assign o3 = {v3[(P3 + zero) +: 3], a[2:0]} >> 1;
 localparam int P4 = 33; wire [7:0] z4 = 33; function automatic int g4(int x); return x; endfunction wire [32:0] v4 = {33{1'b1}}; always_ff @(posedge clk) o4 <= c ? v4[P4] : a;
 localparam int P5 = 97; wire [7:0] z5 = 97; function automatic int g5(int x); return x; endfunction logic [129:0] v5; always_ff @(posedge clk) v5 <= {v5, a[7:0]}; assign o5 = v5[P5 +: 33];
endmodule
