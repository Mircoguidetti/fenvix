
module ts16(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam K=3; function automatic int f(input int x); f=K+x; begin localparam K=5; f=f+K; end endfunction assign y=f(a); assign e=32'(a)+8; endmodule 
