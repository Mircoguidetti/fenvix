module c520000173(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 12;
 logic [3:0] r1;
 logic [3:0] r2;
 logic [3:0] r3 = 12;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r3 = r2 ^ 1; end
 wire [3:0] w = r0 | r3; wire c0 = w[0]; wire c1 = r3[3];
 always @(negedge clk) r0 <= r0 + 1;
 always @(negedge clk) r1 <= r1 ^ b;
 always @(posedge clk) r2 <= r1 ^ b;
 always_ff @(posedge clk or negedge c1) if (!c1) y0 <= 13; else y0 <= r0;
 always_comb begin y1 = r3 + b; if (c1) y1 = y1 + 3; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge clk) y3 <= y3 + r1;
endmodule
