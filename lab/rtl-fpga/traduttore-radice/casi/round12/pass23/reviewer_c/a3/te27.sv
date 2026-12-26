
module te27(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic int f(input logic [3:0] x); casez(x) 4'b1???: f=3; default f=0; endcase endfunction assign y=(f(4'd9))'(a); assign e=a[2:0]; endmodule 
