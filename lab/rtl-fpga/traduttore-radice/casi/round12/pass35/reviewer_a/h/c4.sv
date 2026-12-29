module t(input [7:0] a, c, input b, output reg y); wire [7:0] s; assign s=a; function f(input x); f = x ^ s[3]; endfunction always @* y=f(s[0]); endmodule
