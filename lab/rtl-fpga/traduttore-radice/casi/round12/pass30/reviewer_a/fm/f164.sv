module f164(input clk, input [10:0] a, input [2:0] b, output reg [14:0] y, output reg [14:0] z, output [14:0] w, output reg [10:0] q);
  function automatic [10:0] f(input [10:0] x, input e); integer i; case (x[1:0]) 2'd0: begin f[0] = ^x; for (i = 1; i < 11; i = i + 1) f[i] = f[i-1] ^ x[i]; end 2'd1: begin {f[10:10], f[9:0]} = x + 11'd6; end default: f = x; endcase endfunction
  function automatic [10:0] g(input [10:0] x, input e); integer i; reg [10:0] t; begin begin {t[10:7], t[6:0]} = x + 11'd0; end g = ~t; end endfunction
  task automatic k(input [10:0] x, input e, output [10:0] o); integer i; if (e) begin o[10:5] = x[5:0]; o[4:0] = ~x[4:0]; end else o = x + 1; endtask
  reg [10:0] h;
  assign w = (f(q,1'b1) == f(a,1'b1));
  always @(posedge clk) begin y <= (f(a ^ q,b[0]) > 11'd9); z <= ^f(a,1'b1); k(a, b[1], h); q <= h >> 1; end
endmodule
