module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] q; always_ff @(posedge clk) begin : p for (int i=0;i<4;i++) begin if (a[i]) disable p; q[i] <= ~q[i]; end y <= q; end endmodule
