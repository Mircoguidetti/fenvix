module tmr #(parameter W=8)(input clk, rst_n, ld, en, input [W-1:0] v, output logic [W-1:0] c, output logic irq); always_ff @(posedge clk or negedge rst_n) if (!rst_n) {c, irq} <= 0; else if (ld) c <= v; else if (en) begin c <= c - 1; irq <= c == 1; end endmodule
module m4(input clk, clk2, rst_n, input [1:0] ld, input [7:0] v, output [7:0] c0, output [15:0] c1, output [1:0] irq); // CLK: clk=2,clk2=6@1
 logic [2:0] ps; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ps <= 0; else ps <= ps + 1; tmr t0(clk, rst_n, ld[0], &ps, v, c0, irq[0]); tmr #(16) t1(clk2, rst_n, ld[1], irq[0], {2{v}}, c1, irq[1]);
endmodule
