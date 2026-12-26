interface I; logic [7:0] x; function automatic [7:0] f(input [7:0] y); return x + y; endfunction endinterface
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
I i(); assign i.x = a; assign o = i.f(b); assign e = 8'(a + b);
endmodule
