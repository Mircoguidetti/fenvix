module a08_auto_var_init(input clk, input s, input [7:0] d, input [7:0] e, output reg [7:0] q);
always_ff @(posedge clk) begin automatic logic [7:0] t = d ^ e; if (s) t = t + 1; q <= t; end
endmodule
