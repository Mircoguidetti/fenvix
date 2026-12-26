module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [7:0] f(logic [7:0] x, logic [7:0] z=3, int q=x+z); return x*z+q; endfunction
assign y=f(a); assign r=8'(a*3+a+3);

endmodule
