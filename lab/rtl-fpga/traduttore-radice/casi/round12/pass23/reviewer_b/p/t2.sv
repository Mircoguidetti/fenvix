module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function int f(input logic [3:0] x); int c; c=c+x; return c; endfunction localparam K=f(3),L=f(3); assign y={K,L}; assign r={32'd3,32'd3};

endmodule
