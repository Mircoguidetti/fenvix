module A1_ciclo_sampled(input clk, input [2:0] n, input [7:0] d, output logic [7:0] y);
  always @(posedge clk) begin
    y <= 0;
    for (int i = 0; i < $sampled(n); i++) y[i] <= d[i];
  end
endmodule
