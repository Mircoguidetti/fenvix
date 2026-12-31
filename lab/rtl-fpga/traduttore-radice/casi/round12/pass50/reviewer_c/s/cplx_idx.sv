
module cplx_idx (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] m [27]; always_ff @(posedge clk) begin if (v && a < 3 && b < 3 && d[1:0] < 3) m[a * 9 + b * 3 + d[1:0]] <= e; y <= (a < 3 && b < 3) ? m[a * 9 + b * 3] : 0; end
endmodule
