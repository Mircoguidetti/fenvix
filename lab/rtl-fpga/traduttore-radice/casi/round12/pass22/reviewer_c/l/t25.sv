module t25(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] n; always_comb begin n = y; case (a[1:0]) 0: n = y+1; 1: n = y-1; endcase end always_ff @(posedge clk) y<=n; endmodule
