module c #(parameter int P=255)(output [31:0] o); assign o=P; endmodule
module t(input clk, output [31:0] y,e); localparam logic signed [3:0] W=4'sd1; localparam logic signed [7:0] M=8'(W-4'sd2); c #(.P(8'(W-4'sd2))) u(y); assign e=-1; endmodule
