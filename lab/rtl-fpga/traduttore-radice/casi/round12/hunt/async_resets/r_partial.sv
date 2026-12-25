module r_partial(input clk, rst, input [3:0] d, output logic [3:0] q, r); always_ff @(posedge clk or posedge rst) begin if (rst) q <= 0; else begin q <= d; end r <= q; end endmodule
