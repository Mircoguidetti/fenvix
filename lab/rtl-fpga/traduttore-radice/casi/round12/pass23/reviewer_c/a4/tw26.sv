
module tw26(input clk, en, input [15:0] a, b, output logic [63:0] y, e); typedef logic [3:0][3:0] T; function automatic T f(input int n); T v; v='0; v[n]=9; v[n-1][n]=1; return v; endfunction localparam T K=f(4); assign y=K; assign e=0; endmodule 
