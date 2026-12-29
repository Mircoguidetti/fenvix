module t(input [7:0] a, c, input b, output y); struct packed {logic [3:0] p; logic [3:0] q;} s; assign s=a; function f(input x); f = x ^ s.p[3]; endfunction assign y=f(s.p[0]); endmodule
