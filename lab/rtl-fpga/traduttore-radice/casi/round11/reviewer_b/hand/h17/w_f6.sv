//C clk=2
module w_f6(input clk, input [3:0] d, input [3:0] e, output reg [3:0] y, output [3:0] z); reg [3:0] t; always @(posedge clk) begin if (d[0]) t = e; y <= t + 1; end assign z = t; endmodule
