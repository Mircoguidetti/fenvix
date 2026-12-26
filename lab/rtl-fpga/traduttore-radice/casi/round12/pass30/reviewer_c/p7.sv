module p7(input clk, input [6:0] a, b, input m, output reg y, output reg [15:0] z);
 typedef struct packed {logic [2:0] h; logic [3:0] l;} s_t;
 function s_t f(input [6:0] x, input m); 
  if (m) f = x; else begin f.h = x[2:0]; f.l = x[6:3]; end
 endfunction
 always @(posedge clk) begin y <= f(a, m) == b; z <= f(b, m) + 16'd1; end
endmodule
