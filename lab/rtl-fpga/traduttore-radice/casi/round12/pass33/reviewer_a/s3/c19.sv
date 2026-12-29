module t(input clk, output logic [3:0] y); logic [3:0] w; always_comb w = 4'd6; initial y = w; always_ff @(posedge clk) y <= y + 1; endmodule
