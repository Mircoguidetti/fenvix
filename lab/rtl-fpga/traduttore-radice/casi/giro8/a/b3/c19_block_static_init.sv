module c19_block_static_init(input clk, input s, input [3:0] a, output reg [3:0] q); always_ff @(posedge clk) begin static int cnt = 5; cnt = cnt + a; q <= cnt; end
endmodule
