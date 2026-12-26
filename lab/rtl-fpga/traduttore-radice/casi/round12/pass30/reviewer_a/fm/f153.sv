module f153(input clk, input [99:0] a, input [2:0] b, output reg [103:0] y, output reg [103:0] z, output [103:0] w, output reg [99:0] q);
  function [99:0] f(input [99:0] x, input e); integer i; begin f[0] = ^x; for (i = 1; i < 100; i = i + 1) f[i] = f[i-1] ^ x[i]; end endfunction
  function [99:0] g(input [99:0] x, input e); integer i; reg [99:0] t; begin begin begin t[0] = ^x; for (i = 1; i < 100; i = i + 1) t[i] = t[i-1] ^ x[i]; end if (e) begin t[99:66] = x[33:0]; t[65:0] = ~x[65:0]; end end g = ~t; end endfunction
  task k(input [99:0] x, input e, output [99:0] o); integer i; case (x[1:0]) 2'd0: begin o[99:99] = x[0:0]; o[98:0] = ~x[98:0]; end 2'd1: begin o[99:29] = x[70:0]; o[28:0] = ~x[28:0]; end default: o = 0; endcase endtask
  reg [99:0] h;
  assign w = -f(a ^ q,b[0]);
  always @(posedge clk) begin y <= f(a,1'b1) + 1; z <= {4'd0, f(q,b[0])}; k(q, b[1], h); q <= h; end
endmodule
