
module th7(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam K=3; function automatic int f(input int x); int r; r=x+K; f=r; endfunction assign y=f(a); assign e=32'(a)+3; endmodule 
