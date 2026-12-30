module r1(input logic [0:0] clk, input [0:0] rst_n, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk or negedge rst_n) if (!rst_n) q<=1; else q<=d; endmodule
