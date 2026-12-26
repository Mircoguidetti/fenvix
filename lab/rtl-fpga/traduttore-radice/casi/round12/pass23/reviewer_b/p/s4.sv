module module_n #(parameter N=1)(output [63:0] o); assign o=N; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam N=2; module_n #(.N(N+1)) u(y); assign r=3;

endmodule
