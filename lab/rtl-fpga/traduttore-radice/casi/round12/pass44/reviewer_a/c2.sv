module c2(input [7:0] a, b, output [7:0] y, z, u, v, w);
 localparam int K = 3; localparam N = 2'(K); typedef logic signed [3:0] s4; localparam s4 T = 4'(12);
 assign y = a + 2'(K); assign z = a >> 2'(K); assign u = N < 0 ? a : b; assign v = {4'd0, 4'(K+8)} + 4'(K+8); assign w = T > 0 ? a : b;
endmodule
