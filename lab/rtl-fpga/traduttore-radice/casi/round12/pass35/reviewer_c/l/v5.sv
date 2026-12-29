module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] n; always_comb begin case (a[1:0]) 0: n = a; 1: n = ~a; default: n = 4'hx; endcase end always @(posedge clk) y <= n; endmodule
