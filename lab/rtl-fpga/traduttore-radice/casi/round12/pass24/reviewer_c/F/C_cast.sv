module top(input signed [7:0] s, input [15:0] a, output [15:0] y, e, p, q);
  assign y = 16'(a + 16'(s >>> 2));           // the usual "cast the sum" of a filter
  wire signed [7:0] h = s >>> 2;
  assign e = a + {{8{h[7]}}, h};
  typedef struct packed { logic [7:0] id; logic [15:0] v; } r_t;
  wire r_t r = '{id: 8'd1, v: a + 16'(s >>> 2)};
  assign p = r.v;
  assign q = a + 16'(s >>> 2);                // the same without the outer cast
endmodule
