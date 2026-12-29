module t(input clka, clkb, sel, rst_n, input [3:0] d, output reg [3:0] q, output clko_en);
 reg a1, a2, b1, b2; always @(posedge clka or negedge rst_n) if (!rst_n) a1 <= 0; else a1 <= ~sel & ~b2; always @(negedge clka or negedge rst_n) if (!rst_n) a2 <= 0; else a2 <= a1;
 always @(posedge clkb or negedge rst_n) if (!rst_n) b1 <= 0; else b1 <= sel & ~a2; always @(negedge clkb or negedge rst_n) if (!rst_n) b2 <= 0; else b2 <= b1; wire ck = clka & a2 | clkb & b2; always @(posedge ck or negedge rst_n) if (!rst_n) q <= 0; else q <= q + d; assign clko_en = a2 | b2;
endmodule
