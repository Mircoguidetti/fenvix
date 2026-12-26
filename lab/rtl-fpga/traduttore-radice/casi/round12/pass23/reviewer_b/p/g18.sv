module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic bit f(input string s); return s=="abc"; endfunction localparam K=f("abc"),L=f("ab"); assign y={K,L}; assign r=2;

endmodule
