module b10_x_wire_add(input clk, input s, input [3:0] a, output reg [4:0] q);
wire [3:0] t = s ? a : 4'bxxxx; always @(posedge clk) q <= t + 5'd1;
endmodule
