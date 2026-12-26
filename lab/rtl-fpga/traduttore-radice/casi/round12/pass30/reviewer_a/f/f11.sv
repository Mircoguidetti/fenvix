module f11(input clk, input [99:0] a, input [2:0] b, output reg [103:0] y, output reg [103:0] z, output [103:0] w, output reg [99:0] q);
  function automatic [99:0] f(input [99:0] x, input e); integer i; begin begin {f[99:66], f[65:0]} = x + 100'd3; end if (e) begin f[99:66] = x[33:0]; f[65:0] = ~x[65:0]; end end endfunction
  function automatic [99:0] g(input [99:0] x, input e); integer i; reg [99:0] t; begin begin begin t[99:13] = x[86:0]; t[12:0] = ~x[12:0]; end if (e) begin {t[99:39], t[38:0]} = x + 100'd2; end end g = t; end endfunction
  task automatic k(input [99:0] x, input e, output [99:0] o); integer i; begin {o[99:58], o[57:0]} = x + 100'd2; end endtask
  reg [99:0] h;
  assign w = f(a,b[0]) / 3;
  always @(posedge clk) begin y <= (f(~a,1'b1) > 100'd9); if (b[2]) z <= {4'd0, f(a ^ q,b[1])}; k(a, b[1], h); q <= h >> 1; end
endmodule
