module f108(input clk, input [11:0] a, input [2:0] b, output reg [15:0] y, output reg [15:0] z, output [15:0] w, output reg [11:0] q);
  function automatic [11:0] f(input [11:0] x, input e); integer i; begin {f[11:5], f[4:0]} = x + 12'd6; end endfunction
  function automatic [11:0] g(input [11:0] x, input e); integer i; reg [11:0] t; begin if (e) for (i = 0; i < 12; i = i + 1) t[i] = x[11-i]; else t = ~x; g = t ^ (t >> 1); end endfunction
  task automatic k(input [11:0] x, input e, output [11:0] o); integer i; case (x[1:0]) 2'd0: begin o[11:2] = x[9:0]; o[1:0] = ~x[1:0]; end 2'd1: begin o[11:2] = x[9:0]; o[1:0] = ~x[1:0]; end default: o = 0; endcase endtask
  reg [11:0] h;
  assign w = (b[0] ? f(a ^ q,1'b1) : a);
  always @(posedge clk) begin y <= {4'd0, g(~a,b[0])}; if (b[2]) z <= (b[0] ? f(a ^ q,b[0]) : a); k(f(a,b[0]), b[1], h); q <= h; end
endmodule
