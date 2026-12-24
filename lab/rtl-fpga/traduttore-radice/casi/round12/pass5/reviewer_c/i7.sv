module i7(input clk, input [7:0] d, input [2:0] s, output logic [7:0] y);
  // rotating priority: two loops, one after the other
  logic f;
  always_comb begin
    y = 0; f = 0;
    for (int i = 0; i < 8; i++) if (!f && d[i] && i >= s) begin y[i] = 1; f = 1; end
    for (int i = 0; i < 8; i++) if (!f && d[i]) begin y[i] = 1; f = 1; end
  end
endmodule
