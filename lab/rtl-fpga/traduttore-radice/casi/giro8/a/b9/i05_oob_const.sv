module i05_oob_const(input clk, input [7:0] a, output reg [3:0] q, output reg r); always @(posedge clk) begin q <= a[9:6]; r <= a[8]; end endmodule
