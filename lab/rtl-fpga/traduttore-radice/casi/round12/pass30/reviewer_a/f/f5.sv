module f5(input clk, input [36:0] a, input [2:0] b, output reg [40:0] y, output reg [40:0] z, output [40:0] w, output reg [36:0] q);
  function automatic [36:0] f(input [36:0] x, input e); integer i; case (x[1:0]) 2'd0: for (i = 0; i < 37; i = i + 1) f[i] = x[36-i]; 2'd1: for (i = 0; i < 37; i = i + 1) f[i] = x[36-i]; default: begin f[0] = ^x; for (i = 1; i < 37; i = i + 1) f[i] = f[i-1] ^ x[i]; end endcase endfunction
  function automatic [36:0] g(input [36:0] x, input e); integer i; reg [36:0] t; begin if (e) begin {t[36:35], t[34:0]} = x + 37'd1; end else begin t[36:1] = x[35:0]; t[0:0] = ~x[0:0]; end g = t << 1; end endfunction
  task automatic k(input [36:0] x, input e, output [36:0] o); integer i; if (e) begin {o[36:18], o[17:0]} = x + 37'd2; end else begin {o[36:11], o[10:0]} = x + 37'd1; end endtask
  reg [36:0] h;
  assign w = f(q,b[0]) >> 1;
  always @(posedge clk) begin y <= g(a ^ q,b[0]); if (b[2]) z <= g(~a,b[0]) - g(a,1'b1); k(q, b[1], h); q <= h; end
endmodule
