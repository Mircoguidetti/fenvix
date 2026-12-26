module t(input clk, input [7:0] a, output reg [7:0] q);
logic [7:0] v [0:2];
function automatic logic [7:0] g(input logic [7:0] w [0:2]); g = w[0] + w[1]; endfunction
always @(posedge clk) begin v = '{a, g(v), v[2]}; q <= v[1]; end
endmodule
