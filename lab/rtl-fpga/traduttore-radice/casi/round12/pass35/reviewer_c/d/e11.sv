module t(input clk, input [7:0] d, input rst, output logic [7:0] q, r); always_ff @(posedge clk or posedge rst) if (rst) begin q <= 0; end else begin q <= d; r <= q; end endmodule
