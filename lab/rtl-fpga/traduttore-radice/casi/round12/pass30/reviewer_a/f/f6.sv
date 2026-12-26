module f6(input clk, input [10:0] a, input [2:0] b, output reg [14:0] y, output reg [14:0] z, output [14:0] w, output reg [10:0] q);
  function [10:0] f(input [10:0] x, input e); integer i; case (x[1:0]) 2'd0: for (i = 0; i < 11; i = i + 1) f[i] = x[10-i]; 2'd1: begin {f[10:6], f[5:0]} = x + 11'd5; end default: for (i = 0; i < 11; i = i + 1) f[i] = ^(x >> i); endcase endfunction
  function [10:0] g(input [10:0] x, input e); integer i; reg [10:0] t; begin if (e) begin {t[10:9], t[8:0]} = x + 11'd8; end else for (i = 0; i < 11; i = i + 1) t[i] = x[i] ^ e; g = ~t; end endfunction
  task k(input [10:0] x, input e, output [10:0] o); integer i; case (x[1:0]) 2'd0: for (i = 0; i < 11; i = i + 1) o[i] = ^(x >> i); 2'd1: for (i = 0; i < 11; i = i + 1) o[i] = ^(x >> i); default: begin o[0] = ^x; for (i = 1; i < 11; i = i + 1) o[i] = o[i-1] ^ x[i]; end endcase endtask
  reg [10:0] h;
  assign w = f(~a,1'b1) >> b[1:0];
  always @(posedge clk) begin y <= &f(a ^ q,b[0]); z <= f(a ^ q,b[1]) >> b[1:0]; k(a, b[1], h); q <= h >> 1; end
endmodule
