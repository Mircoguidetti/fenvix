// register file of latches with a clock gate for each row, write data in a register (negative phase), read by one-hot AND-OR
module cg (input logic ck, e, t, output logic o); logic l; always_latch if (!ck) l <= e | t; assign o = l & ck; endmodule
module g02 #(parameter D = 16, W = 32) (input logic clk, rst_n, te, we, input logic [$clog2(D)-1:0] wa, ra, rb, input logic [W-1:0] wd, output logic [W-1:0] qa, qb, output logic [W-1:0] qr);
  logic [W-1:0] m [D]; logic [W-1:0] wq; logic [D-1:0] ck, sel; logic gw; cg g0 (.ck(clk), .e(we), .t(te), .o(gw));
  always_ff @(posedge gw or negedge rst_n) if (!rst_n) wq <= '0; else wq <= wd;
  for (genvar i = 0; i < D; i++) begin : r assign sel[i] = we & wa == i; cg g (.ck(clk), .e(sel[i]), .t(te), .o(ck[i])); always_latch if (ck[i]) m[i] = wq; end
  always_comb begin qa = '0; for (int i = 0; i < D; i++) qa |= {W{ra == i}} & m[i]; end assign qb = m[rb]; always_ff @(posedge clk) qr <= m[ra] ^ m[rb];
endmodule
