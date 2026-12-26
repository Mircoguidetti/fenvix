module f48(input clk, input [39:0] a, input [2:0] b, output reg [43:0] y, output reg [43:0] z, output [43:0] w, output reg [39:0] q);
  function [39:0] f(input [39:0] x, input e); integer i; case (x[1:0]) 2'd0: begin f[39:28] = x[11:0]; f[27:0] = ~x[27:0]; end 2'd1: begin f[39:10] = x[29:0]; f[9:0] = ~x[9:0]; end default: for (i = 0; i < 40; i = i + 1) f[i] = x[i] ^ e; endcase endfunction
  function [39:0] g(input [39:0] x, input e); integer i; reg [39:0] t; begin if (e) begin t[39:33] = x[6:0]; t[32:0] = ~x[32:0]; end else begin t[39:31] = x[8:0]; t[30:0] = ~x[30:0]; end g = t ^ (t >> 1); end endfunction
  task k(input [39:0] x, input e, output [39:0] o); integer i; for (i = 0; i < 40; i = i + 1) o[i] = x[39-i]; endtask
  reg [39:0] h;
  assign w = f(q,1'b1) - g(a ^ q,1'b1);
  always @(posedge clk) begin y <= f(~a,b[1]) % 7; z <= (f(q,1'b1) == g(a,b[1])); k(a, b[1], h); q <= h + 1; end
endmodule
