module t(input clk, input [3:0] a, output logic [3:0] y); int s; always @(posedge clk) begin s = 0; for (int i=0;i<4;i++) begin if (i == 2) continue; s += a[i] * i; end y <= s; end endmodule
