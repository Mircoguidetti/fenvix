module f39(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function [23:0] f(input [23:0] x, input e); integer i; begin for (i = 0; i < 24; i = i + 1) f[i] = x[23-i]; if (e) begin {f[23:19], f[18:0]} = x + 24'd0; end end endfunction
  function [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin case (x[1:0]) 2'd0: begin t[0] = ^x; for (i = 1; i < 24; i = i + 1) t[i] = t[i-1] ^ x[i]; end 2'd1: begin t[23:1] = x[22:0]; t[0:0] = ~x[0:0]; end default: begin t[0] = ^x; for (i = 1; i < 24; i = i + 1) t[i] = t[i-1] ^ x[i]; end endcase g = t; end endfunction
  task k(input [23:0] x, input e, output [23:0] o); integer i; case (x[1:0]) 2'd0: for (i = 0; i < 24; i = i + 1) o[i] = ^(x >> i); 2'd1: begin o[0] = ^x; for (i = 1; i < 24; i = i + 1) o[i] = o[i-1] ^ x[i]; end default: for (i = 0; i < 24; i = i + 1) o[i] = x[i] ^ e; endcase endtask
  reg [23:0] h;
  assign w = g(a ^ q,1'b1);
  always @(posedge clk) begin y <= (b[0] ? f(~a,1'b1) : a); if (b[2]) z <= {4'd0, f(q,b[0])}; k(a, b[1], h); q <= h; end
endmodule
