module f107(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function automatic [23:0] f(input [23:0] x, input e); integer i; begin begin {f[23:10], f[9:0]} = x + 24'd2; end if (e) begin {f[23:18], f[17:0]} = x + 24'd1; end end endfunction
  function automatic [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin case (x[1:0]) 2'd0: begin t[0] = ^x; for (i = 1; i < 24; i = i + 1) t[i] = t[i-1] ^ x[i]; end 2'd1: for (i = 0; i < 24; i = i + 1) t[i] = x[i] ^ e; default: t = x + 1; endcase g = t + x; end endfunction
  task automatic k(input [23:0] x, input e, output [23:0] o); integer i; if (e) begin o[23:19] = x[4:0]; o[18:0] = ~x[18:0]; end else o = ~x; endtask
  reg [23:0] h;
  assign w = f(~a,b[0]) >> b[1:0];
  always @(posedge clk) begin y <= f(q,b[1]) * 3; if (b[2]) z <= $signed(g(a ^ q,b[1])); k(f(q,b[0]), b[1], h); q <= h >> 1; end
endmodule
