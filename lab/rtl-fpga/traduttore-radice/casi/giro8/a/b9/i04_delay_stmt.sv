module i04_delay_stmt(input clk, input e, input [3:0] a, output reg [3:0] q); always @(posedge clk) begin #1; if (e) q <= a; end endmodule
