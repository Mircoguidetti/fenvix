module a07_auto_var_block(input clk, input s, input [7:0] d, input [7:0] e, output reg [7:0] q);
always @(posedge clk) begin automatic logic [7:0] t; if (s) t = d; q <= t + e; end
endmodule
