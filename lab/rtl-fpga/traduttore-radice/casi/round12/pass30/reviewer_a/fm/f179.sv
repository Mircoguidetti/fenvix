module f179(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function [23:0] f(input [23:0] x, input e); integer i; for (i = 0; i < 24; i = i + 1) f[i] = ^(x >> i); endfunction
  function [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin begin for (i = 0; i < 24; i = i + 1) t[i] = ^(x >> i); if (e) begin t[23:19] = x[4:0]; t[18:0] = ~x[18:0]; end end g = t ^ (t >> 1); end endfunction
  task k(input [23:0] x, input e, output [23:0] o); integer i; case (x[1:0]) 2'd0: begin o[0] = ^x; for (i = 1; i < 24; i = i + 1) o[i] = o[i-1] ^ x[i]; end 2'd1: begin {o[23:5], o[4:0]} = x + 24'd5; end default: o = ~x; endcase endtask
  reg [23:0] h;
  assign w = {4'd0, g(~a,b[0])};
  always @(posedge clk) begin y <= (f(a,b[1]) > 24'd9); z <= &g(~a,b[0]); k(q, b[1], h); q <= h >> 1; end
endmodule
