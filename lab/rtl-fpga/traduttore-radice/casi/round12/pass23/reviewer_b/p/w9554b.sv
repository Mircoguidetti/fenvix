module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [68:0] f(input logic [68:0] x); logic [68:0] t; {t[68:32],t[31:0]}={x[36:0],x[68:37]}; f=-t; endfunction logic [68:0] q; assign q=f({w[4:0],a,b,w,sa,sb}); assign y=q>>5; logic [68:0] x,t; assign x={w[4:0],a,b,w,sa,sb}; assign t={x[36:0],x[68:37]}; wire [68:0] n=~t+1; assign r=n>>5;

endmodule
