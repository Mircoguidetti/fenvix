module c #(parameter int P=255)(output [31:0] o); assign o=P; endmodule
module t(input clk, output [31:0] y,e); function automatic logic signed [7:0] f(int x); return -x; endfunction c #(.P(f(1))) u(y); assign e=-1; endmodule
