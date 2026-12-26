
module te22(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic int f(input logic [3:0] x); casez(x) 4'b1???: f=3; default f=0; endcase endfunction always_comb case(a[1:0]) f(4'd9): y=7; default: y=8; endcase assign e=a[1:0]==3?7:8; endmodule 
