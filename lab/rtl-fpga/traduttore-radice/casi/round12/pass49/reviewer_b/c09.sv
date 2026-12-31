//C clk2x=2,clk=4 rst_n
module c09(input clk, clk2x, rst_n, input signed [7:0] a0, b0, a1, b1, output logic signed [16:0] y);
 // double pumped multiplier: phase found by a toggle on the slow clock
 logic t, t1, t2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) t <= 0; else t <= ~t;
 always_ff @(posedge clk2x) {t2, t1} <= {t1, t}; wire ph = t1 ^ t2;
 logic signed [7:0] ra0, rb0, ra1, rb1, x, z; logic signed [15:0] m, m1; always_ff @(posedge clk) begin ra0 <= a0; rb0 <= b0; ra1 <= a1; rb1 <= b1; end
 always_ff @(posedge clk2x) begin x <= ph ? ra0 : ra1; z <= ph ? rb0 : rb1; m <= x * z; m1 <= m; end
 always_ff @(posedge clk) y <= m + m1;
endmodule
