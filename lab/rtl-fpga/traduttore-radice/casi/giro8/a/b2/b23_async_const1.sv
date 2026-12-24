module b23_async_const1(input clk, input rst, input [3:0] d, output reg [3:0] q, output reg z);
always @(posedge clk or posedge rst) if (rst) begin q <= 4'hC; z <= 1; end else begin q <= d; z <= ^q; end
endmodule
