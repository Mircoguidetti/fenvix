module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] c; assign c=b; function automatic logic [7:0] f(logic [7:0] x); f=x^c; begin logic [7:0] c; c=x; f=f+c; end endfunction assign y=f(a); assign r=8'((a^b)+a);

endmodule
