module g5(input clk, clk2, sel, rst_n, input [7:0] a, output logic [7:0] y, output logic [7:0] z);
 // CLK: clk=2,clk2=6@1
 logic s1, s2, t1, t2; always_ff @(negedge clk or negedge rst_n) if (!rst_n) {s2,s1} <= 0; else {s2,s1} <= {s1, ~sel & ~t2}; always_ff @(negedge clk2 or negedge rst_n) if (!rst_n) {t2,t1} <= 0; else {t2,t1} <= {t1, sel & ~s2};
 wire ck = (clk & s2) | (clk2 & t2); always_ff @(posedge ck or negedge rst_n) if (!rst_n) y <= 0; else y <= y + a; always_ff @(posedge clk) z <= y ^ z;
endmodule
