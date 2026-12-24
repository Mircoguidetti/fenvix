module b18_init_wire(input clk, input a, input [3:0] d, output reg [3:0] q);
wire [3:0] w = 4'd9; reg [3:0] t = w; always @(posedge clk) begin if (a) t <= d; q <= t; end
endmodule
