module f45(input clk, input [36:0] a, input [2:0] b, output reg [40:0] y, output reg [40:0] z, output [40:0] w, output reg [36:0] q);
  function [36:0] f(input [36:0] x, input e); integer i; begin begin f[0] = ^x; for (i = 1; i < 37; i = i + 1) f[i] = f[i-1] ^ x[i]; end if (e) begin f[0] = ^x; for (i = 1; i < 37; i = i + 1) f[i] = f[i-1] ^ x[i]; end end endfunction
  function [36:0] g(input [36:0] x, input e); integer i; reg [36:0] t; begin for (i = 0; i < 37; i = i + 1) t[i] = x[36-i]; g = t; end endfunction
  task k(input [36:0] x, input e, output [36:0] o); integer i; case (x[1:0]) 2'd0: for (i = 0; i < 37; i = i + 1) o[i] = x[i] ^ e; 2'd1: for (i = 0; i < 37; i = i + 1) o[i] = x[36-i]; default: begin o[0] = ^x; for (i = 1; i < 37; i = i + 1) o[i] = o[i-1] ^ x[i]; end endcase endtask
  reg [36:0] h;
  assign w = f(q,b[0]) - f(a,b[0]);
  always @(posedge clk) begin y <= g(a ^ q,1'b1) - f(a,b[1]); if (b[2]) z <= -g(a,b[1]); k(q, b[1], h); q <= h; end
endmodule
