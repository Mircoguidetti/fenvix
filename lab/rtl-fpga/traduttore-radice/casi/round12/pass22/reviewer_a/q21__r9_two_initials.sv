// r9 two initials
module t(input clk, input [3:0] a, output logic [7:0] g); logic [7:0] x = 3, y; initial y = x + 1; initial begin x = 9; end always_ff @(posedge clk) begin x <= x + a; y <= y + x; end assign g = y; endmodule
