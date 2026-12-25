module c521000285(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 7;
 logic [3:0] r1 = 5;
 logic [3:0] r2;
 logic [3:0] r3 = 10;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = r0 + 1; end
 initial begin for (int i = 0; i < 4; i++) r2[i] = i[0]; if (r2[0]) r0 = f(4); for (int i = 0; i < 4; i++) r2[i] = i[1]; end
 initial begin if (r0[0]) r2 = r3 + 1; r1 = 12; end
 wire [3:0] w = r1 | r1; wire c0 = r0[0]; wire c1 = r3[1];
 always @(posedge clk) r0 <= a;
 always @(negedge clk) r1 <= b[0] ? r1 : a;
 always @(posedge clk) r2 <= r2 + 1;
 always @(posedge clk) r3 <= r3 ^ b;
 always_ff @(negedge c0) y0 <= r1 + b;
 always @(posedge c1) y1 = w ^ y1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + r0;
endmodule
