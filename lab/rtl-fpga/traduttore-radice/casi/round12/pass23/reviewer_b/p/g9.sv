module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] m[3]; m='{x,x+1,x+2}; m='{8'd9,m[0],m[1]}; return m[2]+m[1]; endfunction localparam K=f(4); assign y=K; assign r=9;

endmodule
