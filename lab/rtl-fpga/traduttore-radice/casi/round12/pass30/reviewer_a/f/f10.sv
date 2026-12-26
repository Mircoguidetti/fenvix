module f10(input clk, input [4:0] a, input [2:0] b, output reg [8:0] y, output reg [8:0] z, output [8:0] w, output reg [4:0] q);
  function [4:0] f(input [4:0] x, input e); integer i; begin for (i = 0; i < 5; i = i + 1) f[i] = ^(x >> i); if (e) begin {f[4:3], f[2:0]} = x + 5'd2; end end endfunction
  function [4:0] g(input [4:0] x, input e); integer i; reg [4:0] t; begin begin {t[4:3], t[2:0]} = x + 5'd1; end g = t ^ (t >> 1); end endfunction
  task k(input [4:0] x, input e, output [4:0] o); integer i; case (x[1:0]) 2'd0: for (i = 0; i < 5; i = i + 1) o[i] = x[4-i]; 2'd1: begin o[0] = ^x; for (i = 1; i < 5; i = i + 1) o[i] = o[i-1] ^ x[i]; end default: begin {o[4:3], o[2:0]} = x + 5'd4; end endcase endtask
  reg [4:0] h;
  assign w = ^g(~a,1'b1);
  always @(posedge clk) begin y <= f(a,b[0]); if (b[2]) z <= g(q,b[0]) + 1; k(g(a ^ q,1'b1), b[1], h); q <= h + 1; end
endmodule
