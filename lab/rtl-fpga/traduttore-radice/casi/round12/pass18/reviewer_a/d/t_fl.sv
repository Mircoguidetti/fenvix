module sx(input [7:0] x [3:0], output [7:0] y [3:0]); genvar i; for (i=0;i<4;i++) assign y[i] = x[i] + i; endmodule
module sb(input a, input [1:0] b, output c); assign c = a ^ b[1]; endmodule
interface bi #(parameter W=8)(input clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); function automatic logic hs(); return v & r; endfunction endinterface
module t_fl(input clk, input [7:0] a, output logic ok);
  localparam real X = 2.5; localparam int N = X * 3; localparam int M = -2.5; localparam int K = $rtoi(3.9); localparam int C = $ceil(100.0/7); logic [N-1:0] v; assign v = a; assign ok = N == 8 && M == -3 && K == 3 && C == 15;
endmodule
