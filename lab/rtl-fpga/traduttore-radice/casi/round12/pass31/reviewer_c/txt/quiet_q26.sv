//C clk=2
module t(input clk, a, input [3:0] d, output reg [3:0] y); logic w; always_comb w = a & !a; always @* y = d; reg [3:0] g; always @(w) g = 3; initial g = 2; wire o = ^g; reg h; always @(posedge clk) h <= o; endmodule
