module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input logic signed [7:0] x); return x; endfunction localparam K=f(8'd200), L=f(-1), M=f(4'sd9); assign y={16'(K),16'(L),16'(M)}; assign r={16'(-56),16'hffff,16'(-7)};

endmodule
