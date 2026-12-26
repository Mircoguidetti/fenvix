module c #(parameter int P=255)(output [31:0] o); assign o=P; endmodule
module t(input clk, output [31:0] y,e); localparam logic signed [7:0] A[2]='{-8'sd1,8'sd3}; c #(.P(A[0])) u(y); assign e=-1;  endmodule
