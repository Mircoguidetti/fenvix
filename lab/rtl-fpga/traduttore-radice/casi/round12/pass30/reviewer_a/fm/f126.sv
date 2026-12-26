module f126(input clk, input [4:0] a, input [2:0] b, output reg [8:0] y, output reg [8:0] z, output [8:0] w, output reg [4:0] q);
  function automatic [4:0] f(input [4:0] x, input e); integer i; begin begin f[4:2] = x[2:0]; f[1:0] = ~x[1:0]; end if (e) begin {f[4:4], f[3:0]} = x + 5'd3; end end endfunction
  function automatic [4:0] g(input [4:0] x, input e); integer i; reg [4:0] t; begin if (e) begin t[4:4] = x[0:0]; t[3:0] = ~x[3:0]; end else t = x; g = t << 1; end endfunction
  task automatic k(input [4:0] x, input e, output [4:0] o); integer i; case (x[1:0]) 2'd0: begin o[4:3] = x[1:0]; o[2:0] = ~x[2:0]; end 2'd1: begin o[4:4] = x[0:0]; o[3:0] = ~x[3:0]; end default: o = 0; endcase endtask
  reg [4:0] h;
  assign w = f(q,b[1]) >> 1;
  always @(posedge clk) begin y <= f(~a,b[1]) >> b[1:0]; z <= -f(~a,b[0]); k(q, b[1], h); q <= h >> 1; end
endmodule
