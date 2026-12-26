module sc225(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 38; wire [7:0] z0 = 38; function automatic int g0(int x); return x; endfunction wire [39:0] v0 = {4{a}}; assign o0 = v0[z0 +: 3];
 localparam int P1 = 0; wire [7:0] z1 = 0; function automatic int g1(int x); return x; endfunction wire [7:0] v1 = {8{1'b1}}; always_comb begin automatic logic [7:0] q = g1(0); o1 = v1[q +: 40]; if (c) begin q = q - 1; o1 = v1[q +: 40] + 1; end end
 localparam int P2 = 64; wire [7:0] z2 = 64; function automatic int g2(int x); return x; endfunction wire [63:0] v2 = {4{a}}; always_ff @(posedge clk) o2 <= c ? v2[g2(64) +: 40] : a;
 localparam int P3 = 62; wire [7:0] z3 = 62; function automatic int g3(int x); return x; endfunction wire [63:0] v3 = 64'h5a5a5a5a5; assign o3 = v3[(P3 + zero)];
 localparam int P4 = 0; wire [7:0] z4 = 0; function automatic int g4(int x); return x; endfunction logic [7:0] v4; always_ff @(posedge clk) v4 <= {v4, a[7:0]}; always_ff @(posedge clk) o4 <= c ? v4[P4 +: 8] : a;
 localparam int P5 = 65; wire [7:0] z5 = 65; function automatic int g5(int x); return x; endfunction wire [64:0] v5 = {65{1'b1}}; assign o5 = {v5[g5(65) +: 8], a[2:0]} >> 1;
endmodule
