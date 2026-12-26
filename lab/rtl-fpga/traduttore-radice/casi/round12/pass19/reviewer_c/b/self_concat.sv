module t(input clk, input [7:0] a, output reg [7:0] q);
logic [7:0] v [0:2];
always_ff @(posedge clk) begin {v[0], v[1], v[2]} = {a, v[0], v[1]}; q <= v[2]; end
endmodule
