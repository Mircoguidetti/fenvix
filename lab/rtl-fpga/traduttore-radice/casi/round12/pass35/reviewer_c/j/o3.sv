module m #(parameter L=0, H=15)(input signed [3:0] n, input [15:0] v, output y); logic [H:L] w; assign w = v; assign y = w[n]; endmodule
module t(input clk, input signed [3:0] n, input [15:0] v, output [2:0] y); m #(0,15) a(n,v,y[0]); m #(-8,7) b(n,v,y[1]); m #(-4,11) c(n,v,y[2]); endmodule
