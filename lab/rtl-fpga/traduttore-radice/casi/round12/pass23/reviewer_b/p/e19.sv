module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input int x); int T[3]; T='{1,5,9}; if (x inside {T}) return 3; return 1; endfunction localparam K=f(5), L=f(8); assign y={K,L}; assign r={32'd3,32'd1};

endmodule
