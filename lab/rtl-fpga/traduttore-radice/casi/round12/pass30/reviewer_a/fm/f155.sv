module f155(input clk, input [36:0] a, input [2:0] b, output reg [40:0] y, output reg [40:0] z, output [40:0] w, output reg [36:0] q);
  function automatic [36:0] f(input [36:0] x, input e); integer i; begin begin {f[36:18], f[17:0]} = x + 37'd3; end if (e) for (i = 0; i < 37; i = i + 1) f[i] = x[i] ^ e; end endfunction
  function automatic [36:0] g(input [36:0] x, input e); integer i; reg [36:0] t; begin begin t[36:12] = x[24:0]; t[11:0] = ~x[11:0]; end g = t ^ (t >> 1); end endfunction
  task automatic k(input [36:0] x, input e, output [36:0] o); integer i; for (i = 0; i < 37; i = i + 1) o[i] = x[36-i]; endtask
  reg [36:0] h;
  assign w = f(a ^ q,b[0]) % 7;
  always @(posedge clk) begin y <= -g(a,1'b1); z <= ^f(~a,1'b1); k(g(q,1'b1), b[1], h); q <= h + 1; end
endmodule
