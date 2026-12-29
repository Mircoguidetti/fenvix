module t(input clk, input [3:0] a, b, output [3:0] w);
struct packed {logic [1:0] h, l;} s; assign s = a; function [3:0] f(input x); f = {3'b0,x} + s.l; endfunction assign w = f(s.h[1]);
endmodule
