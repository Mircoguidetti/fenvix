module c28_wide_index(input clk, input [255:0] a, input [4:0] i, input [7:0] j, output reg [7:0] q, output reg r, output reg [31:0] s); always @(posedge clk) begin q <= a[i*8 +: 8]; r <= a[j]; s <= a[{i[2:0], 5'd0} +: 32]; end
endmodule
