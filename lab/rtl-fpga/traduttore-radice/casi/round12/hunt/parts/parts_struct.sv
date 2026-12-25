module parts_struct(input logic clk, input logic c, input logic [7:0] a, b, output logic [11:0] q);
  typedef struct packed { logic [3:0] sum, mid, low; } t;
  t x;
  assign x.low = a[3:0] + 4'd5;
  always_comb begin x.mid = b[4:1]; if (c) x.mid = x.low ^ b[3:0]; end
  assign x.sum = x.mid + x.low;
  assign q = x;
endmodule
