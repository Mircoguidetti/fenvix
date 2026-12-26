module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input shortint x); byte b; b=x; return b*2; endfunction localparam K=f(200); assign y=32'(K); assign r=64'(32'(-112))|64'hffffffff00000000;

endmodule
