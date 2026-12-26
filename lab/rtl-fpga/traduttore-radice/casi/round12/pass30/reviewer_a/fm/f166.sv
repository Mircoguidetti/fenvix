module f166(input clk, input [11:0] a, input [2:0] b, output reg [15:0] y, output reg [15:0] z, output [15:0] w, output reg [11:0] q);
  function automatic [11:0] f(input [11:0] x, input e); integer i; begin begin {f[11:1], f[0:0]} = x + 12'd5; end if (e) for (i = 0; i < 12; i = i + 1) f[i] = x[i] ^ e; end endfunction
  function automatic [11:0] g(input [11:0] x, input e); integer i; reg [11:0] t; begin case (x[1:0]) 2'd0: begin t[0] = ^x; for (i = 1; i < 12; i = i + 1) t[i] = t[i-1] ^ x[i]; end 2'd1: begin t[11:3] = x[8:0]; t[2:0] = ~x[2:0]; end default: t = x; endcase g = f(t, e); end endfunction
  task automatic k(input [11:0] x, input e, output [11:0] o); integer i; begin o[11:7] = x[4:0]; o[6:0] = ~x[6:0]; end endtask
  reg [11:0] h;
  assign w = (f(a,b[0]) > 12'd9);
  always @(posedge clk) begin y <= f(~a,b[0]) >> 1; if (b[2]) z <= f(a,b[1]) - f(q,b[1]); k(q, b[1], h); q <= h; end
endmodule
