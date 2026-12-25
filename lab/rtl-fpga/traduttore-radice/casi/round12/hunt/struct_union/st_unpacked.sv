module st_unpacked(input clk, input [7:0] d, input c, output [7:0] o);
  typedef struct { logic [7:0] a; logic [3:0] b; } t; t s, n;
  always_comb begin n = s; if (c) n.a = d; n.b = s.a[3:0]; end
  always_ff @(posedge clk) s <= n;
  assign o = s.a ^ {4'b0, s.b};
endmodule
