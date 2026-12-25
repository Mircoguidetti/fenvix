module r_blocking(input clk, rst, input [3:0] d, output logic [3:0] q, r); always @(posedge clk or posedge rst) if (rst) begin q = 0; r = 0; end else begin q = q + d; r = q ^ r; end endmodule
