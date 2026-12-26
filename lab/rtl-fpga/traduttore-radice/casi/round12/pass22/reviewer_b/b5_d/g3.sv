module c #(parameter W=4, parameter M=W-1, localparam K=1<<M, parameter logic [M:0] D='1)(output [31:0] o); if (K+4'd8>16) assign o={16'(D),16'd1}; else assign o={16'(D),16'd2}; endmodule
module t(input clk, input a, output [31:0] y,e,y1,e1,y2,e2); c u(y); assign e={16'hf,16'd2}; c #(6) v(y1); assign e1={16'h3f,16'd1}; c #(.W(5),.D(5'd9)) w(y2); assign e2={16'd9,16'd1}; endmodule
