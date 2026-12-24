module t(input clk, input [7:0] a, input [2:0] n, output logic [7:0] y, z);
 logic [7:0] tot;
 task automatic f(input logic [2:0] k, ref logic [7:0] x);     // `ref`: x IS tot
  if (k == 0) return;
  x = x + 8'd1; tot = {tot[6:0], tot[7]}; f(k - 3'd1, x);
 endtask
 always_ff @(posedge clk) begin tot = a; f(n, tot); y <= tot; end
 assign z = tot;
endmodule
