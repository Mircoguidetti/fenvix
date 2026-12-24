module v_blkstatic2(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
always @(posedge clk) begin : blk static logic [7:0] t = 8'd77; if (a) t = d; q <= t; end
always @(posedge clk) begin : blk2 automatic logic [7:0] t = 8'd77; if (a) t = d; p <= t; end
endmodule
