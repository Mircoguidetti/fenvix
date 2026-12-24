module b28_rst_noelse(input clk, input rst, input [3:0] d, output reg [3:0] q);
always @(posedge clk or posedge rst) begin q <= d; if (rst) q <= 4'h5; end
endmodule
