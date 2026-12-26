module h3(input [15:0] a, output [15:0] y, z, w, v);
 localparam logic [8:1] EN = 8'hff; localparam int N = 0;
 for (genvar i = 0; i < 8; i++) begin : G if (EN[i]) assign y[i] = a[i]; else assign y[i] = 1'b1; end assign y[15:8] = 0;
 assign z = EN[N] ? 1 : 2; localparam int K = EN[N] ? 5 : 6; assign w = K; function automatic int f(input logic [8:1] e); return e[0] ? 7 : 8; endfunction localparam int Q = f(EN); assign v = Q;
endmodule
