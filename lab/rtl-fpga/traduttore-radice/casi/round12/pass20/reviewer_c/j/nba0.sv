module t_nba0(input clk, input [7:0] a, output logic [7:0] o); logic ck2; always @(posedge clk) ck2 <= ~ck2; logic [7:0] q; always @(posedge clk) q <= a; always @(posedge ck2) o <= q; endmodule
