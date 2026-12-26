
module te26(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic int f(input logic [3:0] x); casez(x) 4'b1???: f=3; default f=0; endcase endfunction function automatic int g(input int q); localparam W=f(4'd9); return q+W; endfunction assign y=g(a); assign e=32'(a)+3; endmodule 
