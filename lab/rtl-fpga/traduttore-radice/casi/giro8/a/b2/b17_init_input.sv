module b17_init_input(input clk, input a, input [3:0] d, output reg [3:0] q);
reg [3:0] t; initial t = ~d; always @(posedge clk) begin if (a) t <= d; q <= t; end
endmodule
