module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] v; assign v=a; function automatic logic [7:0] f(input logic [7:0] x); f=v+x; begin logic [7:0] v; v=x; f=f+v; end endfunction assign y=f(b); assign r=8'(a+b+b);

endmodule
