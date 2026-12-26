module f22(input clk, input [11:0] a, input [2:0] b, output reg [15:0] y, output reg [15:0] z, output [15:0] w, output reg [11:0] q);
  function [11:0] f(input [11:0] x, input e); integer i; begin {f[11:3], f[2:0]} = x + 12'd1; end endfunction
  function [11:0] g(input [11:0] x, input e); integer i; reg [11:0] t; begin case (x[1:0]) 2'd0: for (i = 0; i < 12; i = i + 1) t[i] = ^(x >> i); 2'd1: for (i = 0; i < 12; i = i + 1) t[i] = x[i] ^ e; default: begin t[11:9] = x[2:0]; t[8:0] = ~x[8:0]; end endcase g = t << 1; end endfunction
  task k(input [11:0] x, input e, output [11:0] o); integer i; begin for (i = 0; i < 12; i = i + 1) o[i] = x[11-i]; if (e) begin o[0] = ^x; for (i = 1; i < 12; i = i + 1) o[i] = o[i-1] ^ x[i]; end end endtask
  reg [11:0] h;
  assign w = g(~a,b[0]) >> 1;
  always @(posedge clk) begin y <= g(a ^ q,1'b1) - f(q,b[0]); z <= (b[0] ? g(a ^ q,1'b1) : a); k(g(a,b[1]), b[1], h); q <= h >> 1; end
endmodule
