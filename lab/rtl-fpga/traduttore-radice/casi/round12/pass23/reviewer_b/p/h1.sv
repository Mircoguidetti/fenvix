module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [6:2] f(input logic [1:0] d); f=0; f[1+:2]=d; endfunction localparam logic [6:2] K=f(3); assign y=K; assign r=1;

endmodule
