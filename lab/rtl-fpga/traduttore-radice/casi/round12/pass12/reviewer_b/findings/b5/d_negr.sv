//T d_negr
module d_negr(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
logic [3:-4] t; logic [-1:-8] u; assign t=a; assign u=b; assign y={t[-4],t[3:-1],u[-1],u[-8]}; assign z={t[0-:4],u[-3-:4],t[i-4],u[-8+i]};
endmodule
