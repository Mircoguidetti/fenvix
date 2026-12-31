//TOP t
module t(input clk, input [1:0] r, c, input [7:0] a, output logic [31:0] y);
  logic [3:0][7:0] st [3]; assign st[0] = {4{a}};
  for (genvar s = 0; s < 2; s++) begin : G logic [7:0] lo, hi; always_comb begin lo = st[s][0]; hi = st[s][1]; if (st[s][0] > st[s][1]) begin lo = st[s][1] + r; hi = st[s][0]; end end
    assign st[s+1] = {hi, lo, st[s][2], st[s][3]}; end
  always_ff @(posedge clk) y <= st[2];
endmodule
