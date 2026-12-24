//C clk=2
module k_b(input clk, input rst_n, input en, input clr, input a, output reg q); always @(posedge clk or negedge rst_n) if (!rst_n) q <= 0; else if (en) q <= a; always @(posedge clk) if (clr) q <= ~q; endmodule
