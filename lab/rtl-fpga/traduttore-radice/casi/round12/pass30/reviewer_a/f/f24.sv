module f24(input clk, input [69:0] a, input [2:0] b, output reg [73:0] y, output reg [73:0] z, output [73:0] w, output reg [69:0] q);
  function automatic [69:0] f(input [69:0] x, input e); integer i; if (e) begin f[69:22] = x[47:0]; f[21:0] = ~x[21:0]; end else begin f[69:22] = x[47:0]; f[21:0] = ~x[21:0]; end endfunction
  function automatic [69:0] g(input [69:0] x, input e); integer i; reg [69:0] t; begin begin t[69:37] = x[32:0]; t[36:0] = ~x[36:0]; end g = t << 1; end endfunction
  task automatic k(input [69:0] x, input e, output [69:0] o); integer i; begin {o[69:60], o[59:0]} = x + 70'd1; end endtask
  reg [69:0] h;
  assign w = f(~a,b[1]) >> 1;
  always @(posedge clk) begin y <= g(a ^ q,b[0]) * 3; if (b[2]) z <= f(~a,1'b1) * 3; k(a, b[1], h); q <= h; end
endmodule
