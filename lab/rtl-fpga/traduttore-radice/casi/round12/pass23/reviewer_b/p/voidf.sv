module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic void f(input logic [7:0] x, output logic [7:0] p,q); p=x+1; q=x-1; endfunction logic [7:0] p,q; always_comb f(a,p,q); assign y={p,q}; assign r={8'(a+1),8'(a-1)};

endmodule
