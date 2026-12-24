module q6(input clk, input [2:0] n, input [7:0] a, output logic [7:0] y);
  logic [7:0] t; logic d;
  always_ff @(posedge clk) begin
    d = 0; t = a;
    for (int k = 0; k < 8 && !d; k++) begin if (k == n) d = 1; else t = {t[6:0], t[7]} ^ y; y[k] <= t[0]; end
  end
endmodule
