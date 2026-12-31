module cg(input clk, en, te, output g); logic l; always_latch if (!clk) l = en | te; assign g = clk & l; endmodule
module t(input clk, clk2, rst_n, sel, te, en, input [7:0] d, output logic [7:0] q, r, output logic [1:0] div);
 logic a1,a2,b1,b2; wire ck, gck;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) a1<=0; else a1 <= ~sel & ~b2;
 always_ff @(negedge clk or negedge rst_n) if (!rst_n) a2<=0; else a2 <= a1;
 always_ff @(posedge clk2 or negedge rst_n) if (!rst_n) b1<=0; else b1 <= sel & ~a2;
 always_ff @(negedge clk2 or negedge rst_n) if (!rst_n) b2<=0; else b2 <= b1;
 assign ck = (clk & a2) | (clk2 & b2); cg u(ck, en, te, gck);
 always_ff @(posedge ck or negedge rst_n) if (!rst_n) q<=0; else q <= d + q;
 always_ff @(posedge gck) r <= q;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) div <= 0; else div[0] <= ~div[0];
 always_ff @(posedge div[0] or negedge rst_n) if (!rst_n) div[1] <= 0; else div[1] <= ~div[1];
endmodule
