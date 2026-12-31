
module cross_reg (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] p, q; always_ff @(posedge clk) begin p <= q; q <= p ^ d; {p[0], q[0]} <= {q[0], v}; end assign y = p + q;
endmodule
