
module initmem2 (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] m [64]; initial begin foreach (m[i]) m[i] = 16'hffff; end always_ff @(posedge clk) begin if (v) m[{a, b}] <= d; y <= m[{b, a}]; end
endmodule
