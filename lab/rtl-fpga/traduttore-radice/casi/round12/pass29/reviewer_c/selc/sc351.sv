module sc351(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 66; wire [7:0] z0 = 66; function automatic int g0(int x); return x; endfunction logic [64:0] v0; always_ff @(posedge clk) v0 <= {v0, a[7:0]}; always_ff @(posedge clk) o0 <= c ? v0[(P0 + zero) +: 8] : a;
 localparam int P1 = 100; wire [7:0] z1 = 100; function automatic int g1(int x); return x; endfunction wire [99:0] v1 = 100'h5a5a5a5a5; assign o1 = v1[100 +: 33];
 localparam int P2 = 65; wire [7:0] z2 = 65; function automatic int g2(int x); return x; endfunction logic [63:0] v2; always_ff @(posedge clk) v2 <= {v2, a[7:0]}; always_comb begin o2 = 0; for (int j = 0; j < 3; j++) o2 = o2 ^ (v2[g2(65) + j +: 8] << j); end
 localparam int P3 = 30; wire [7:0] z3 = 30; function automatic int g3(int x); return x; endfunction logic [30:0] v3; always_ff @(posedge clk) v3 <= {v3, a[7:0]}; always_comb begin automatic logic [7:0] q = 30; o3 = v3[q +: 40]; if (c) begin q = q - 1; o3 = v3[q +: 40] + 1; end end
 localparam int P4 = 32; wire [7:0] z4 = 32; function automatic int g4(int x); return x; endfunction logic [39:0] v4; always_comb begin v4 = '1; v4[7:0] = a[7:0]; end assign o4 = v4[z4];
 localparam int P5 = 24; wire [7:0] z5 = 24; function automatic int g5(int x); return x; endfunction wire [32:0] v5 = {33{1'b1}}; assign o5 = v5[(P5 + zero) +: 8];
endmodule
