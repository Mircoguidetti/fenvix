module t(input clk, input signed [2:0] n, input [2:0] u, input [15:0] v, output [3:0] y); logic [7:-8] w; assign w = v; `define S(a,i) a[i]
assign y = {`S(w,u), `S(w,n), `S(w,n+1), `S(w,$signed(u))}; endmodule
