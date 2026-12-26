
module tj1(input clk, en, input [15:0] a, b, output logic [63:0] y, e); parameter A=4,B=2; function automatic [63:0] f(input int q); localparam T={A,B}; return T; endfunction assign y=f(0); assign e=64'h400000002; endmodule 
