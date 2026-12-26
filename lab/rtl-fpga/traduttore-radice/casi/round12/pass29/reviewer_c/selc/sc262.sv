module sc262(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 24; wire [7:0] z0 = 24; function automatic int g0(int x); return x; endfunction wire [64:0] v0 = 65'h5a5a5a5a5; always_ff @(posedge clk) o0 <= c ? v0[z0 +: 40] : a;
 localparam int P1 = 64; wire [7:0] z1 = 64; function automatic int g1(int x); return x; endfunction logic [64:0] v1; always_comb begin v1 = '1; v1[7:0] = a[7:0]; end assign o1 = v1[g1(64) +: 3];
 localparam int P2 = 68; wire [7:0] z2 = 68; function automatic int g2(int x); return x; endfunction logic [69:0] v2; always_ff @(posedge clk) v2 <= {v2, a[7:0]}; assign o2 = v2[g2(68) +: 3];
 localparam int P3 = 26; wire [7:0] z3 = 26; function automatic int g3(int x); return x; endfunction wire [64:0] v3 = {65{1'b1}}; always_comb begin o3 = 0; for (int j = 0; j < 3; j++) o3 = o3 ^ (v3[g3(26) + j +: 40] << j); end
 localparam int P4 = 32; wire [7:0] z4 = 32; function automatic int g4(int x); return x; endfunction wire [30:0] v4 = 31'h5a5a5a5a5; always_comb begin o4 = 0; for (int j = 0; j < 3; j++) o4 = o4 ^ (v4[32 + j +: 1] << j); end
 localparam int P5 = 60; wire [7:0] z5 = 60; function automatic int g5(int x); return x; endfunction wire [63:0] v5 = {4{a}}; always_comb begin automatic logic [7:0] q = P5; o5 = v5[q +: 8]; if (c) begin q = q - 1; o5 = v5[q +: 8] + 1; end end
endmodule
