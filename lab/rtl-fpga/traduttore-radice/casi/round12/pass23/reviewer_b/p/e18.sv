module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input logic [3:0] x); case(x) inside 1,2,3: return 3; 4'd8: return 1; default: return 0; endcase endfunction localparam K=f(2), L=f(8); assign y={K,L}; assign r={32'd3,32'd1};

endmodule
