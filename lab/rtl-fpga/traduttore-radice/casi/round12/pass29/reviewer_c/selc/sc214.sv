module sc214(input clk, input c, input [31:0] a, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5); wire zero = 0;
 localparam int P0 = 121; wire [7:0] z0 = 121; function automatic int g0(int x); return x; endfunction logic [129:0] v0; always_ff @(posedge clk) v0 <= {v0, a[7:0]}; assign o0 = {v0[(P0 + zero) +: 8], a[2:0]} >> 1;
 localparam int P1 = 96; wire [7:0] z1 = 96; function automatic int g1(int x); return x; endfunction wire [99:0] v1 = {100{1'b1}}; assign o1 = v1[z1 +: 3];
 localparam int P2 = 40; wire [7:0] z2 = 40; function automatic int g2(int x); return x; endfunction logic [39:0] v2; always_ff @(posedge clk) v2 <= {v2, a[7:0]}; assign o2 = {v2[(P2 + zero)], a[2:0]} >> 1;
 localparam int P3 = 7; wire [7:0] z3 = 7; function automatic int g3(int x); return x; endfunction wire [7:0] v3 = {4{a}}; always_ff @(posedge clk) o3 <= c ? v3[(P3 + zero) +: 3] : a;
 localparam int P4 = 64; wire [7:0] z4 = 64; function automatic int g4(int x); return x; endfunction wire [64:0] v4 = 65'h5a5a5a5a5; always_comb begin o4 = 0; for (int j = 0; j < 3; j++) o4 = o4 ^ (v4[64 + j +: 3] << j); end
 localparam int P5 = 8; wire [7:0] z5 = 8; function automatic int g5(int x); return x; endfunction wire [7:0] v5 = {4{a}}; always_comb begin o5 = 0; for (int j = 0; j < 3; j++) o5 = o5 ^ (v5[(P5 + zero) + j +: 1] << j); end
endmodule
