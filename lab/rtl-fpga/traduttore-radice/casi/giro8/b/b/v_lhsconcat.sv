module v_lhsconcat(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
reg [3:0] x, y;
always @(posedge clk) begin {x, y} <= {y, x} + d; {q[7:0], q[15:8]} <= {q[7:0], d}; q[31:16] <= 0; p <= {x, y}; end
endmodule
