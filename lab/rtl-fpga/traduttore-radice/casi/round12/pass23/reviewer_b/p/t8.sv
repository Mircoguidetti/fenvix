module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [7:0] f(input logic [7:0] x); logic [2:0] k; logic [7:0] t; t=0; k=1; {k,t[k]}=x[3:0]; return t|(k<<5); endfunction localparam K=f(8'h0b); assign y=K; assign r=8'ha2;

endmodule
