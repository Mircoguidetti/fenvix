module t(input [3:0] a, output y); struct packed {logic [1:0] x; logic [1:0] z;} s; assign s = a; function f(input x); f = x ^ s.x[0]; endfunction assign y = f(s.z[1]); endmodule
