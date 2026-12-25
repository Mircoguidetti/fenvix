module e4(input clk, input [3:0] a, output logic [3:0] y [3], output logic [3:0] s);
  for (genvar g = 0; g < 3; g++) begin : l wire [3:0] w; assign w = {a[3:2], a[1:0]} / (a ^ 4'(g)); assign y[g] = w + 4'd1; end
  always_ff @(posedge clk) s <= s + l[0].w;
endmodule
