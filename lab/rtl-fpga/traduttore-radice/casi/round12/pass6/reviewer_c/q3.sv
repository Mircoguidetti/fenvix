module q3(input clk, input [7:0] a, input e, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] v; logic ck;
  always @(posedge clk) v[3:0] = v[3:0] + a[3:0];
  always @(posedge clk) begin v[7:4] = a[7:4]; ck = v[5] & e; end
  always @(posedge ck) y <= v;
  assign z = v;
endmodule
