module t(input clk, input [7:0] a, output reg [7:0] q);
logic [7:0] v [0:2];
task automatic sh(ref logic [7:0] x [0:2], input [7:0] d); x = '{d, x[0], x[1]}; endtask
always_ff @(posedge clk) begin sh(v, a); q <= v[2]; end
endmodule
