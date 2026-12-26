
module ts21(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic int f(input int x); return x+1; endfunction if(1) begin:g assign y=f(a); function automatic int f(input int x); return x+2; endfunction end assign e=32'(a)+2; endmodule 
