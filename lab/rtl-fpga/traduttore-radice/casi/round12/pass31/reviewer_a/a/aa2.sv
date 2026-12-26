module t(input clk, input [15:0] a, input signed [15:0] s, output logic [7:0] y, output logic z);
  logic [2:0] r; logic neg;
  always_comb begin
    if (a < 100) r = 0; else if (a >= 100 && a < 5000) r = 1; else if (a >= 5000) r = 2;
    if (s < 0) neg = 1; if (s >= 0) neg = 0;
    y = {r, neg, r, neg}; if (neg) y[0] = r[1]; z = ^r;
  end
endmodule
