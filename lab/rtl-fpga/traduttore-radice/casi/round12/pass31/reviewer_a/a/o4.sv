module t(input clk, input [7:0] d, input e, output logic [7:0] y, z, x);
  parameter EN = 0; wire g = EN & e; logic r; always_ff @(posedge clk) r <= d[0];
  always @(g) if (e) y = d; else y = 0;
  always @(posedge g) z <= d;
  always @(negedge g or posedge clk) x <= d;
endmodule
