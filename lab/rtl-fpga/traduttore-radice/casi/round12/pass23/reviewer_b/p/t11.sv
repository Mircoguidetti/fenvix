module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input int x); real q; q=x; q=q/3.0; return int'(q); endfunction localparam K=f(8),L=f(7); assign y={K,L}; assign r={32'd3,32'd2};

endmodule
