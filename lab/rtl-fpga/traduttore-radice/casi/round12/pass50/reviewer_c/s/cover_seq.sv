
module cover_seq (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
always_ff @(posedge clk) y <= d; sequence s1; v ##1 !v; endsequence cover property (@(posedge clk) s1);
endmodule
