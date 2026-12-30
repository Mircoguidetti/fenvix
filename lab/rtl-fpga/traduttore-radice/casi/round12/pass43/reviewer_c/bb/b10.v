module b10(input clk, input [63:0] d, input [2:0] ofs, input [3:0] n, output reg [63:0] q, output [7:0] st); // unaligned
 wire [127:0] w = {64'b0, d} << {ofs, 3'b000}; reg [55:0] sv; assign st = (8'hff >> (8 - n)) << ofs; always @(posedge clk) begin q <= w[63:0] | sv; sv <= w[127:64]; end endmodule
