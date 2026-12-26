// s10 divided clock nba
module t(input clk, input [7:0] a, output logic [7:0] g, h); logic d = 0; always_ff @(posedge clk) begin d <= ~d; g <= a; end always_ff @(posedge d) h <= g; endmodule
