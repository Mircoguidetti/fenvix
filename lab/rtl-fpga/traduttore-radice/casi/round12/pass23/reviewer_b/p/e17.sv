module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input int n); logic [3:0] t; t=n; case(1'b1) t[3]: return 3; t[2]: return 2; default: return 0; endcase endfunction localparam K=f(9), L=f(4); assign y={K,L}; assign r={32'd3,32'd2};

endmodule
