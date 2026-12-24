module q5(input clk, input [7:0] a, input [2:0] i, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] v, w;
  for (genvar g=0; g<2; g++) begin : l always @(posedge clk) begin v[{g[0], i[1:0]}] = a[g]; w[{g[0], i[1:0]}] <= v[{~g[0], i[1:0]}]; end end
  assign z = v; assign y = w;
endmodule
