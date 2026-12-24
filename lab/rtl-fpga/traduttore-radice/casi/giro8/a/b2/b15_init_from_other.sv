module b15_init_from_other(input clk, input a, input [3:0] d, output reg [3:0] q);
reg [3:0] s = 4'd7; reg [3:0] t; initial t = s + 1; always @(posedge clk) begin if (a) t <= d; q <= t; if (d == 3) s <= d; end
endmodule
