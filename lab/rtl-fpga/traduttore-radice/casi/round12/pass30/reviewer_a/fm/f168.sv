module f168(input clk, input [10:0] a, input [2:0] b, output reg [14:0] y, output reg [14:0] z, output [14:0] w, output reg [10:0] q);
  function automatic [10:0] f(input [10:0] x, input e); integer i; case (x[1:0]) 2'd0: begin {f[10:3], f[2:0]} = x + 11'd3; end 2'd1: begin f[10:4] = x[6:0]; f[3:0] = ~x[3:0]; end default: f = 0; endcase endfunction
  function automatic [10:0] g(input [10:0] x, input e); integer i; reg [10:0] t; begin if (e) begin {t[10:2], t[1:0]} = x + 11'd1; end else t = 0; g = ~t; end endfunction
  task automatic k(input [10:0] x, input e, output [10:0] o); integer i; case (x[1:0]) 2'd0: begin o[0] = ^x; for (i = 1; i < 11; i = i + 1) o[i] = o[i-1] ^ x[i]; end 2'd1: begin o[10:7] = x[3:0]; o[6:0] = ~x[6:0]; end default: o = x + 1; endcase endtask
  reg [10:0] h;
  assign w = g(a,b[0]) / 3;
  always @(posedge clk) begin y <= f(q,b[1]); z <= ^f(a,b[0]); k(a, b[1], h); q <= h + 1; end
endmodule
