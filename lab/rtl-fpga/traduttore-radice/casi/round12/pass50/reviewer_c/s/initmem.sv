
module initmem (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] m [8]; initial for (int i = 0; i < 8; i++) m[i] = 16'(i * i); always_ff @(posedge clk) begin if (v) m[a] <= d; y <= m[b]; end
endmodule
