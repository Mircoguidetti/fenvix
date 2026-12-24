module q2(input clk, input clk2, input [7:0] a, input e, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] v;
  always @(posedge clk) v[3:0] = a[3:0];
  always @(posedge clk2) v[7:4] = a[7:4];
  assign z = ~v;
  always @(posedge clk) y <= z;
endmodule
