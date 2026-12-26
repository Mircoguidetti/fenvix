module sc147(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 32; wire [7:0] z0 = 32; function automatic int g0(int x); return x; endfunction logic [32:0] v0; always_comb begin v0 = '1; v0[7:0] = a[7:0]; end assign o0 = v0[32 +: 33];
 localparam int P1 = 64; wire [7:0] z1 = 64; function automatic int g1(int x); return x; endfunction wire [63:0] v1 = {64{1'b1}}; always_ff @(posedge clk) o1 <= c ? v1[64 +: 33] : a;
 localparam int P2 = 0; wire [7:0] z2 = 0; function automatic int g2(int x); return x; endfunction logic [30:0] v2; always_ff @(posedge clk) v2 <= {v2, a[7:0]}; always_comb begin automatic logic [7:0] q = z2; o2 = v2[q +: 33]; if (c) begin q = q - 1; o2 = v2[q +: 33] + 1; end end
 localparam int P3 = 40; wire [7:0] z3 = 40; function automatic int g3(int x); return x; endfunction wire [39:0] v3 = {40{1'b1}}; always_comb begin o3 = 0; for (int j = 0; j < 3; j++) o3 = o3 ^ (v3[(P3 + zero) + j +: 3] << j); end
 localparam int P4 = 31; wire [7:0] z4 = 31; function automatic int g4(int x); return x; endfunction logic [32:0] v4; always_ff @(posedge clk) v4 <= {v4, a[7:0]}; assign o4 = v4[(P4 + zero) +: 40];
 localparam int P5 = 40; wire [7:0] z5 = 40; function automatic int g5(int x); return x; endfunction logic [39:0] v5; always_ff @(posedge clk) v5 <= {v5, a[7:0]}; always_comb begin o5 = 0; for (int j = 0; j < 3; j++) o5 = o5 ^ (v5[z5 + j +: 1] << j); end
endmodule
