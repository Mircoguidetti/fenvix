module m #(parameter logic [1:0] N=3)(output logic [7:0] o); function automatic logic [7:0] g(input logic [1:0] n); g=1; repeat(n+2'd1) g=g<<1; endfunction localparam logic [7:0] W=g(N); assign o=W; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
m u(y[7:0]); assign y[63:8]=0; assign r=1;

endmodule
