module f2(input clk, input [4:0] a, input [2:0] b, output reg [8:0] y, output reg [8:0] z, output [8:0] w, output reg [4:0] q);
  function [4:0] f(input [4:0] x, input e); integer i; begin f[0] = ^x; for (i = 1; i < 5; i = i + 1) f[i] = f[i-1] ^ x[i]; end endfunction
  function [4:0] g(input [4:0] x, input e); integer i; reg [4:0] t; begin case (x[1:0]) 2'd0: begin t[0] = ^x; for (i = 1; i < 5; i = i + 1) t[i] = t[i-1] ^ x[i]; end 2'd1: for (i = 0; i < 5; i = i + 1) t[i] = ^(x >> i); default: begin {t[4:3], t[2:0]} = x + 5'd8; end endcase g = f(t, e); end endfunction
  task k(input [4:0] x, input e, output [4:0] o); integer i; case (x[1:0]) 2'd0: for (i = 0; i < 5; i = i + 1) o[i] = ^(x >> i); 2'd1: begin {o[4:3], o[2:0]} = x + 5'd6; end default: begin {o[4:2], o[1:0]} = x + 5'd8; end endcase endtask
  reg [4:0] h;
  assign w = &f(~a,b[0]);
  always @(posedge clk) begin y <= g(~a,b[1]) >> 1; if (b[2]) z <= (b[0] ? g(~a,b[1]) : a); k(a, b[1], h); q <= h; end
endmodule
