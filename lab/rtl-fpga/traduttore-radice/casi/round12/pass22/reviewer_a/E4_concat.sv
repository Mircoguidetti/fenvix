module t(input [7:0] a, output logic [7:0] g, h);
  always @(posedge {a[0], a[1]}) g <= g + 1;   // the standard: the last bit, a[1]
  always @(posedge a[1]) h <= h + 1;
endmodule
