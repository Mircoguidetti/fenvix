module f30(input clk, input [36:0] a, input [2:0] b, output reg [40:0] y, output reg [40:0] z, output [40:0] w, output reg [36:0] q);
  function automatic [36:0] f(input [36:0] x, input e); integer i; begin f[36:17] = x[19:0]; f[16:0] = ~x[16:0]; end endfunction
  function automatic [36:0] g(input [36:0] x, input e); integer i; reg [36:0] t; begin begin {t[36:25], t[24:0]} = x + 37'd2; end g = t; end endfunction
  task automatic k(input [36:0] x, input e, output [36:0] o); integer i; begin for (i = 0; i < 37; i = i + 1) o[i] = x[36-i]; if (e) for (i = 0; i < 37; i = i + 1) o[i] = x[36-i]; end endtask
  reg [36:0] h;
  assign w = {4'd0, g(a ^ q,1'b1)};
  always @(posedge clk) begin y <= &g(a,1'b1); z <= &f(~a,1'b1); k(q, b[1], h); q <= h >> 1; end
endmodule
