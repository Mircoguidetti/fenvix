module f161(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function automatic [23:0] f(input [23:0] x, input e); integer i; if (e) begin f[23:21] = x[2:0]; f[20:0] = ~x[20:0]; end else f = 0; endfunction
  function automatic [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin begin {t[23:16], t[15:0]} = x + 24'd0; end g = f(t, e); end endfunction
  task automatic k(input [23:0] x, input e, output [23:0] o); integer i; begin {o[23:20], o[19:0]} = x + 24'd1; end endtask
  reg [23:0] h;
  assign w = (b[0] ? g(a,b[0]) : a);
  always @(posedge clk) begin y <= ^g(a ^ q,b[1]); if (b[2]) z <= g(a,b[0]) + 1; k(q, b[1], h); q <= h + 1; end
endmodule
