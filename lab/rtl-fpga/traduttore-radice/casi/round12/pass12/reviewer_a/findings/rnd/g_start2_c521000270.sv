module c521000270(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 2;
 logic [3:0] r1;
 logic [3:0] r2 = 8;
 logic [3:0] r3;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin for (int i = 0; i < 4; i++) r3[i] = i[1]; end
 initial begin r3 = 14; for (int i = 0; i < 4; i++) r3[i] = i[0]; if (r0[2]) r3 = f(14); end
 initial begin for (int i = 0; i < 4; i++) r2[i] = i[1]; r0 = r1 + 3; r0 = 6; end
 wire [3:0] w = r2 & r2; wire c0 = r0 < r1; wire c1 = ~c0;
 always @(posedge clk) r0 <= b[0] ? r0 : a;
 always @(posedge clk) r1 <= b[0] ? r1 : a;
 always @(posedge clk) r2 <= r1 ^ b;
 always @(posedge clk) r3 <= r3 ^ b;
 always_ff @(negedge c0) y0 <= r1;
 always @(c0) y1 = w ^ y1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + r3;
endmodule
