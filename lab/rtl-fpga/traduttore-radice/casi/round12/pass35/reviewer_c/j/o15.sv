module t(input clk, input [3:0] n, input [7:0] d, output logic [7:0] y); logic [8:1] v; always @(posedge clk) begin v <= d; if (n > 0 && n < 9) y[1:0] <= v[n +: 2]; y[3:2] <= v[n -: 2]; end endmodule
