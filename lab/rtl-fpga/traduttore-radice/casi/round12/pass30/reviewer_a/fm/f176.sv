module f176(input clk, input [4:0] a, input [2:0] b, output reg [8:0] y, output reg [8:0] z, output [8:0] w, output reg [4:0] q);
  function [4:0] f(input [4:0] x, input e); integer i; if (e) for (i = 0; i < 5; i = i + 1) f[i] = x[i] ^ e; else f = x + 1; endfunction
  function [4:0] g(input [4:0] x, input e); integer i; reg [4:0] t; begin begin for (i = 0; i < 5; i = i + 1) t[i] = x[4-i]; if (e) begin t[0] = ^x; for (i = 1; i < 5; i = i + 1) t[i] = t[i-1] ^ x[i]; end end g = t + x; end endfunction
  task k(input [4:0] x, input e, output [4:0] o); integer i; begin begin o[0] = ^x; for (i = 1; i < 5; i = i + 1) o[i] = o[i-1] ^ x[i]; end if (e) begin o[0] = ^x; for (i = 1; i < 5; i = i + 1) o[i] = o[i-1] ^ x[i]; end end endtask
  reg [4:0] h;
  assign w = (g(a,b[0]) == g(~a,1'b1));
  always @(posedge clk) begin y <= g(q,1'b1) + 1; if (b[2]) z <= g(a,b[1]) >> 1; k(q, b[1], h); q <= h; end
endmodule
