module t(input clk, input [7:0] a, output reg [7:0] q);
logic [7:0] v [0:2];
typedef logic [7:0] arr [0:2];
function automatic arr sh(input arr x, input [7:0] d); sh = '{d, x[0], x[1]}; endfunction
always_ff @(posedge clk) begin v = sh(v, a); q <= v[2]; end
endmodule
