module d02(input clk, input [7:0] a, output reg [7:0] o);
 function automatic [7:0] f(input [7:0] x, y); f = x / y; endfunction
 always @(posedge clk) o <= f(a, a);
endmodule
