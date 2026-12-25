module d3(input clk, input [7:0] a, b, output logic [7:0] y);
  always_ff @(posedge clk) begin y <= 0;
    for (int i = 0; i < 2; i++) y[i*4 +: 4] <= a[3:0] / (i == 0 ? a[3:0] : b[3:0]);
  end
endmodule
