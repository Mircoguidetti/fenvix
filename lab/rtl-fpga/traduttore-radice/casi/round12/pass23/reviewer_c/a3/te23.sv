
module te23(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic int f(input logic [3:0] x); casez(x) 4'b1???: f=3; default f=0; endcase endfunction always_comb begin y=0; for(int i=0;i<f(4'd9);i++) y=y+1; end assign e=3; endmodule 
