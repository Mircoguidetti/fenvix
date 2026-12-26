module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input logic [2:0] x); return x-3'd5; endfunction localparam K=f(2); assign y=32'(K); assign r=64'hfffffffffffffffd;

endmodule
