module f122(input clk, input [23:0] a, input [2:0] b, output reg [27:0] y, output reg [27:0] z, output [27:0] w, output reg [23:0] q);
  function automatic [23:0] f(input [23:0] x, input e); integer i; case (x[1:0]) 2'd0: for (i = 0; i < 24; i = i + 1) f[i] = x[23-i]; 2'd1: begin {f[23:22], f[21:0]} = x + 24'd2; end default: f = x; endcase endfunction
  function automatic [23:0] g(input [23:0] x, input e); integer i; reg [23:0] t; begin case (x[1:0]) 2'd0: begin {t[23:23], t[22:0]} = x + 24'd3; end 2'd1: begin {t[23:13], t[12:0]} = x + 24'd2; end default: t = x + 1; endcase g = t + x; end endfunction
  task automatic k(input [23:0] x, input e, output [23:0] o); integer i; begin for (i = 0; i < 24; i = i + 1) o[i] = x[23-i]; if (e) begin {o[23:20], o[19:0]} = x + 24'd1; end end endtask
  reg [23:0] h;
  assign w = (b[0] ? g(a ^ q,b[1]) : a);
  always @(posedge clk) begin y <= (g(a,b[1]) == f(a,b[0])); if (b[2]) z <= {4'd0, g(~a,b[0])}; k(f(a,b[1]), b[1], h); q <= h + 1; end
endmodule
