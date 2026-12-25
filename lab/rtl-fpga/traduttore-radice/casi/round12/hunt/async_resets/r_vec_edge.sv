module r_vec_edge(input clk, input [1:0] rst, input [3:0] d, output logic [3:0] q); always @(posedge clk or posedge rst) if (rst[0]) q <= 0; else if (rst[1]) q <= 5; else q <= q + d; endmodule
