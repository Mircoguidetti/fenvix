
module bit_rev_rd (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] m [8]; always_ff @(posedge clk) begin if (v) m[{<<{a}}] <= d; y <= m[{b[0], b[1], b[2]}]; end
endmodule
