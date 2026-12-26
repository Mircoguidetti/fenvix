module f109(input clk, input [36:0] a, input [2:0] b, output reg [40:0] y, output reg [40:0] z, output [40:0] w, output reg [36:0] q);
  function [36:0] f(input [36:0] x, input e); integer i; begin begin {f[36:36], f[35:0]} = x + 37'd0; end if (e) for (i = 0; i < 37; i = i + 1) f[i] = x[i] ^ e; end endfunction
  function [36:0] g(input [36:0] x, input e); integer i; reg [36:0] t; begin begin begin t[0] = ^x; for (i = 1; i < 37; i = i + 1) t[i] = t[i-1] ^ x[i]; end if (e) for (i = 0; i < 37; i = i + 1) t[i] = ^(x >> i); end g = ~t; end endfunction
  task k(input [36:0] x, input e, output [36:0] o); integer i; case (x[1:0]) 2'd0: begin {o[36:11], o[10:0]} = x + 37'd4; end 2'd1: begin o[0] = ^x; for (i = 1; i < 37; i = i + 1) o[i] = o[i-1] ^ x[i]; end default: o = ~x; endcase endtask
  reg [36:0] h;
  assign w = f(a ^ q,1'b1) / 3;
  always @(posedge clk) begin y <= -f(q,b[1]); z <= -g(~a,b[1]); k(a, b[1], h); q <= h; end
endmodule
