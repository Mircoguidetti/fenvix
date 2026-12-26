module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input logic [7:0] a,b); return a+b; endfunction localparam K=f(200,100); assign y=K; assign r=300;

endmodule
