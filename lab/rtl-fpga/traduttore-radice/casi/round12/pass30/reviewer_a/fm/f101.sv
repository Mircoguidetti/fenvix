module f101(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function automatic [23:0] f(input [23:0] x, input e); integer i; case (x[1:0]) 2'd0: begin {f[23:2], f[1:0]} = x + 24'd8; end 2'd1: begin f[23:20] = x[3:0]; f[19:0] = ~x[19:0]; end default: f = ~x; endcase endfunction
  function automatic [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin case (x[1:0]) 2'd0: begin {t[23:23], t[22:0]} = x + 24'd3; end 2'd1: begin t[0] = ^x; for (i = 1; i < 24; i = i + 1) t[i] = t[i-1] ^ x[i]; end default: t = x; endcase g = t + x; end endfunction
  task automatic k(input [23:0] x, input e, output [23:0] o); integer i; if (e) begin o[23:3] = x[20:0]; o[2:0] = ~x[2:0]; end else o = 0; endtask
  reg [23:0] h;
  assign w = g(~a,b[1]) * 3;
  always @(posedge clk) begin y <= ^g(q,b[1]); z <= g(a,b[1]); k(q, b[1], h); q <= h >> 1; end
endmodule
