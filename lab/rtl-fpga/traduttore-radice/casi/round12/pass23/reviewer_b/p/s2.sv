module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input int x); return x+1; endfunction if(1) begin: G assign y=f(a); function automatic int f(input int x); return x+2; endfunction end assign r=a+2;

endmodule
