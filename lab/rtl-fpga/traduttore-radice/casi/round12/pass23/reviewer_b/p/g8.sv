module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [0:3] f(input logic x); f='{x,0,1,1}; endfunction localparam K=f(1); assign y=K; assign r=4'b1011;

endmodule
