module f102(input clk, input [11:0] a, input [2:0] b, output reg [15:0] y, output reg [15:0] z, output [15:0] w, output reg [11:0] q);
  function automatic [11:0] f(input [11:0] x, input e); integer i; case (x[1:0]) 2'd0: begin f[11:9] = x[2:0]; f[8:0] = ~x[8:0]; end 2'd1: begin f[11:7] = x[4:0]; f[6:0] = ~x[6:0]; end default: f = x + 1; endcase endfunction
  function automatic [11:0] g(input [11:0] x, input e); integer i; reg [11:0] t; begin begin for (i = 0; i < 12; i = i + 1) t[i] = x[i] ^ e; if (e) begin t[11:7] = x[4:0]; t[6:0] = ~x[6:0]; end end g = f(t, e); end endfunction
  task automatic k(input [11:0] x, input e, output [11:0] o); integer i; if (e) begin o[11:2] = x[9:0]; o[1:0] = ~x[1:0]; end else o = x; endtask
  reg [11:0] h;
  assign w = f(q,1'b1) * 3;
  always @(posedge clk) begin y <= {f(a,b[1]), b}; z <= (g(~a,b[0]) > 12'd9); k(g(q,1'b1), b[1], h); q <= h; end
endmodule
