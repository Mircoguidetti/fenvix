module v_disable(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
reg [7:0] x;
always @(posedge clk) begin : bb x = d; if (a) disable bb; q <= x; p <= g; end
endmodule
