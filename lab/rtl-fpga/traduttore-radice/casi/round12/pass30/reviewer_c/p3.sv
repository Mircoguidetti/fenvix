module p3(input clk, input [2:0] a, b, input [1:0] p, output reg [15:0] y);
 function [2:0] g(input [2:0] x, input [1:0] p); 
  case (p) 0: g = x; 1: begin g[0] = p[1]; g[2:1] = x[1:0]; end default: begin g[2] = x[0]; g[1:0] = x[2:1]; end endcase
 endfunction
 always @(posedge clk) y <= g(a, p) == b;
endmodule
