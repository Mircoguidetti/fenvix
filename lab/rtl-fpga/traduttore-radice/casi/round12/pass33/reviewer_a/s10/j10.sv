module s(output logic [3:0] q); always_comb q = 4'd9; endmodule
module t(input clk, output logic [3:0] y); wire [3:0] w; s u(w); logic [3:0] r = w; always_ff @(posedge clk) r <= r + w; assign y = r; endmodule
