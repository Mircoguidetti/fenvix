module sc283(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 7; wire [7:0] z0 = 7; function automatic int g0(int x); return x; endfunction logic [7:0] v0; always_ff @(posedge clk) v0 <= {v0, a[7:0]}; always_comb begin automatic logic [7:0] q = 7; o0 = v0[q +: 3]; if (c) begin q = q - 1; o0 = v0[q +: 3] + 1; end end
 localparam int P1 = 70; wire [7:0] z1 = 70; function automatic int g1(int x); return x; endfunction logic [69:0] v1; always_comb begin v1 = '1; v1[7:0] = a[7:0]; end assign o1 = {v1[P1 +: 33], a[2:0]} >> 1;
 localparam int P2 = 40; wire [7:0] z2 = 40; function automatic int g2(int x); return x; endfunction wire [39:0] v2 = {4{a}}; always_comb begin o2 = 0; for (int j = 0; j < 3; j++) o2 = o2 ^ (v2[40 + j +: 1] << j); end
 localparam int P3 = 70; wire [7:0] z3 = 70; function automatic int g3(int x); return x; endfunction logic [1:0][69:0]  fnx_m; assign fnx_m[1] = c; always_ff @(posedge clk) fnx_m[0] <= {fnx_m[0], a[7:0]}; always_ff @(posedge clk) o3 <= c ? fnx_m[0][g3(70) +: 33] : a;
 localparam int P4 = 68; wire [7:0] z4 = 68; function automatic int g4(int x); return x; endfunction wire [69:0] v4 = 70'h5a5a5a5a5; function automatic logic [39:0] f4(input logic [69:0] x, input [7:0] q); return x[q +: 3]; endfunction assign o4 = f4(v4, g4(68));
 localparam int P5 = 32; wire [7:0] z5 = 32; function automatic int g5(int x); return x; endfunction wire [39:0] v5 = {4{a}}; always_ff @(posedge clk) o5 <= c ? v5[P5] : a;
endmodule

// ['round12/pass29/reviewer_c/selc/sc283.sv', 'sc283', '', '', '', 'two answers']
