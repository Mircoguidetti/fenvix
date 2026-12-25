module l3 #(parameter EN = 0)(input clk, input [3:0] a, b, output logic [3:0] q);
  wire hi = 1; logic x; always @(posedge hi) x <= 1;
  wire en = EN; logic [3:0] l;
  always @* if (en) l = b + l; else l = a;
  always_ff @(posedge clk) q <= l + x;
endmodule
