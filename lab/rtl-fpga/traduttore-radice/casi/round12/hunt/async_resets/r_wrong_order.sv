module r_wrong_order(input clk, rst, en, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk or posedge rst) if (en) q <= d; else if (rst) q <= 0; endmodule
