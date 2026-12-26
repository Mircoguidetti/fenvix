module f53(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function [23:0] f(input [23:0] x, input e); integer i; begin begin f[0] = ^x; for (i = 1; i < 24; i = i + 1) f[i] = f[i-1] ^ x[i]; end if (e) for (i = 0; i < 24; i = i + 1) f[i] = x[23-i]; end endfunction
  function [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin case (x[1:0]) 2'd0: begin t[23:9] = x[14:0]; t[8:0] = ~x[8:0]; end 2'd1: for (i = 0; i < 24; i = i + 1) t[i] = x[23-i]; default: begin t[0] = ^x; for (i = 1; i < 24; i = i + 1) t[i] = t[i-1] ^ x[i]; end endcase g = f(t, e); end endfunction
  task k(input [23:0] x, input e, output [23:0] o); integer i; if (e) begin o[23:5] = x[18:0]; o[4:0] = ~x[4:0]; end else begin o[23:12] = x[11:0]; o[11:0] = ~x[11:0]; end endtask
  reg [23:0] h;
  assign w = g(q,b[0]) / 3;
  always @(posedge clk) begin y <= f(~a,b[0]) * 3; z <= f(a,b[1]) % 7; k(f(~a,b[0]), b[1], h); q <= h; end
endmodule
