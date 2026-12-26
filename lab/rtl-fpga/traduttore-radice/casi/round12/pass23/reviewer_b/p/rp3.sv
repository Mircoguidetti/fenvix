module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input logic [2:0] a1,b1); f=0; repeat(a1-b1) f++; endfunction localparam K=f(1,3); assign y=K; assign r=6;

endmodule
