module n1(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 typedef enum logic [2:0] {A=1,B=3,C=6} e_t; e_t e; always_ff @(posedge clk or negedge rst_n) if (!rst_n) e <= A; else if (en) e <= e_t'(a[2:0]); always_comb begin o = e.name() == "B" ? 1 : 0; q = {13'b0, e}; end
endmodule
