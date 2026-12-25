module c521000314(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 6;
 logic [3:0] r1;
 logic [3:0] r2 = 5;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r2 = 8; r1 = 6; for (int i = 0; i < 4; i++) r2[i] = i[0]; end
 initial begin for (int i = 0; i < 4; i++) r2[i] = i[1]; if (r1[3]) r0 = 4; r1 = 1; end
 initial begin r2 = 15; if (r2[1]) r2 = 1; end
 wire [3:0] w = r1 ^ r2; wire c0 = |r0; wire c1 = ~c0;
 always @(posedge clk) r0 <= r0 + 1;
 always @(negedge clk) r1 <= a;
 always @(negedge clk) r2 <= a;
 always_ff @(posedge clk or negedge c1) if (c1) y0 <= 7; else y0 <= r0 + b;
 always @(c0) y1 = r2;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + a;
endmodule
