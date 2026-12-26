// cx1b casex runtime
module t(input [7:0] a, output [31:0] g, h); function automatic int f(input logic [3:0] x); casex (x) 4'b1xxx: f = 1; 4'b01xx: f = 2; default: f = 3; endcase endfunction assign g = f(a); assign h = a[3] ? 1 : a[2] ? 2 : 3; endmodule
