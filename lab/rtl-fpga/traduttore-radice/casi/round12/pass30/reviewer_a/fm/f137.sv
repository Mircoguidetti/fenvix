module f137(input clk, input [10:0] a, input [2:0] b, output reg [14:0] y, output reg [14:0] z, output [14:0] w, output reg [10:0] q);
  function [10:0] f(input [10:0] x, input e); integer i; begin begin f[0] = ^x; for (i = 1; i < 11; i = i + 1) f[i] = f[i-1] ^ x[i]; end if (e) begin f[10:8] = x[2:0]; f[7:0] = ~x[7:0]; end end endfunction
  function [10:0] g(input [10:0] x, input e); integer i; reg [10:0] t; begin case (x[1:0]) 2'd0: for (i = 0; i < 11; i = i + 1) t[i] = x[i] ^ e; 2'd1: begin t[0] = ^x; for (i = 1; i < 11; i = i + 1) t[i] = t[i-1] ^ x[i]; end default: t = 0; endcase g = t ^ (t >> 1); end endfunction
  task k(input [10:0] x, input e, output [10:0] o); integer i; begin begin o[0] = ^x; for (i = 1; i < 11; i = i + 1) o[i] = o[i-1] ^ x[i]; end if (e) for (i = 0; i < 11; i = i + 1) o[i] = ^(x >> i); end endtask
  reg [10:0] h;
  assign w = g(~a,b[1]);
  always @(posedge clk) begin y <= g(a ^ q,b[0]); if (b[2]) z <= $signed(f(~a,1'b1)); k(f(q,b[0]), b[1], h); q <= h >> 1; end
endmodule
