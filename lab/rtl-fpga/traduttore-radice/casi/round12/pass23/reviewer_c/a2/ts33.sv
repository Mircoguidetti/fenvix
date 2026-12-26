package q33; function automatic int f(int x); return X33(x); endfunction function automatic int X33(int x); return x+1; endfunction endpackage
module ts33(input clk, en, input [15:0] a, b, output logic [63:0] y, e); assign y=q33::f(a); assign e=32'(a)+1; endmodule 
