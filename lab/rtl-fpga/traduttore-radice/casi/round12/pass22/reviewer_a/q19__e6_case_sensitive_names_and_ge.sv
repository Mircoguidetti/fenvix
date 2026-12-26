// e6 case sensitive names and generated index
module t(input clk, input [7:0] a, output logic [7:0] g, h); for (genvar i = 0; i < 2; i++) begin : \x[y] logic [7:0] r; always_ff @(posedge clk) r <= a + i; end logic [7:0] R, r; always_ff @(posedge clk) begin R <= a; r <= a + 1; end assign g = R ^ r; assign h = \x[y] [0].r ^ \x[y] [1].r; endmodule
