module l4(input clk, input [3:0] d, input [1:0] i, input rst, output [15:0] o);
  typedef struct packed { logic [3:0] a; logic [3:0] b; logic [7:0] c; } s_t;
  s_t v; 
  always @(posedge clk) if (v.a[0]) v.a = d; else v.a = v.a & d | 1;
  always @(posedge clk) begin if (d[0]) v.b = d; v.b = v.b & {4{d[1]}}; end
  always @(posedge clk) v.c <= {v.a, v.b};
  assign o = v;
endmodule
