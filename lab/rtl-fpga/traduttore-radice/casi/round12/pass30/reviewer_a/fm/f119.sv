module f119(input clk, input [36:0] a, input [2:0] b, output reg [40:0] y, output reg [40:0] z, output [40:0] w, output reg [36:0] q);
  function [36:0] f(input [36:0] x, input e); integer i; begin for (i = 0; i < 37; i = i + 1) f[i] = ^(x >> i); if (e) begin f[36:12] = x[24:0]; f[11:0] = ~x[11:0]; end end endfunction
  function [36:0] g(input [36:0] x, input e); integer i; reg [36:0] t; begin case (x[1:0]) 2'd0: begin t[0] = ^x; for (i = 1; i < 37; i = i + 1) t[i] = t[i-1] ^ x[i]; end 2'd1: begin {t[36:2], t[1:0]} = x + 37'd6; end default: t = x + 1; endcase g = f(t, e); end endfunction
  task k(input [36:0] x, input e, output [36:0] o); integer i; begin o[0] = ^x; for (i = 1; i < 37; i = i + 1) o[i] = o[i-1] ^ x[i]; end endtask
  reg [36:0] h;
  assign w = -f(q,b[0]);
  always @(posedge clk) begin y <= g(q,1'b1) >> 1; if (b[2]) z <= {g(a ^ q,b[1]), b}; k(g(a ^ q,1'b1), b[1], h); q <= h + 1; end
endmodule
