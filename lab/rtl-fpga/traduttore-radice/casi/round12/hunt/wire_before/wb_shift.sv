module wb_shift(input clk, input d, output logic [7:0] y); logic [7:0] x = 0; wire [7:0] n = {x[6:0], d}; always @(posedge clk) begin y <= x ^ n; x = n; end endmodule
