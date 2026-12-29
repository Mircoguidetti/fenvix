module t(input clk, output logic [1:0] y); supply1 a; supply0 b; initial y = {a, b}; always_ff @(posedge clk) y <= ~y; endmodule
