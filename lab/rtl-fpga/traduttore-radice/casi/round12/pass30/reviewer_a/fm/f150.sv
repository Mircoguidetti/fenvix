module f150(input clk, input [39:0] a, input [2:0] b, output reg [43:0] y, output reg [43:0] z, output [43:0] w, output reg [39:0] q);
  function [39:0] f(input [39:0] x, input e); integer i; if (e) begin f[39:20] = x[19:0]; f[19:0] = ~x[19:0]; end else f = 0; endfunction
  function [39:0] g(input [39:0] x, input e); integer i; reg [39:0] t; begin if (e) begin t[39:27] = x[12:0]; t[26:0] = ~x[26:0]; end else t = x; g = t << 1; end endfunction
  task k(input [39:0] x, input e, output [39:0] o); integer i; case (x[1:0]) 2'd0: begin o[0] = ^x; for (i = 1; i < 40; i = i + 1) o[i] = o[i-1] ^ x[i]; end 2'd1: begin {o[39:26], o[25:0]} = x + 40'd0; end default: o = ~x; endcase endtask
  reg [39:0] h;
  assign w = f(q,b[1]) + 1;
  always @(posedge clk) begin y <= f(~a,1'b1); z <= g(~a,b[0]); k(g(a,1'b1), b[1], h); q <= h; end
endmodule
