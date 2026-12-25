module d3(input clk, rst, input [7:0] d, input en, output logic [7:0] q, output tri [7:0] bus, input oe1, oe2, output logic [7:0] l1, output logic gclk_q);
 wire [7:0] d1b = ~d; bufif1 b0 [7:0](bus, d, oe1); assign bus = (oe2 & ~oe1) ? d1b : 8'bz; logic enl; always_latch if (!clk) enl <= en; wire gc = clk & enl;
 always_ff @(posedge gc or posedge rst) if (rst) q<=0; else q<=q+d; always_ff @(posedge gc) gclk_q <= ~gclk_q; always_latch if (en) l1 = d ^ q; endmodule
