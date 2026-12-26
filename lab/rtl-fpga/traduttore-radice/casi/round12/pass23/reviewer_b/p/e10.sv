module module_p #(parameter logic [7:0] K=1)(output [63:0] o); assign o=K; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [7:0] f(int n); f=0; f[n]^=1; endfunction module_p #(.K(f(9))) u(y); assign r=0;

endmodule
