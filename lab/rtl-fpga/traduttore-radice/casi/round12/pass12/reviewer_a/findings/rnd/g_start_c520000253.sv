module c520000253(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 7;
 logic [3:0] r2;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r2 = f(7); r1 = f(13); end
 initial begin for (int i = 0; i < 4; i++) r1[i] = i[0]; for (int i = 0; i < 4; i++) r0[i] = i[0]; r0 = 12; end
 initial begin for (int i = 0; i < 4; i++) r2[i] = i[0]; r2 = f(8); r2 = r2 ^ 1; end
 wire [3:0] w = r1 + r1; wire c0 = w == 1; wire c1 = ~c0;
 always @(negedge clk) r0 <= b[0] ? r0 : a;
 always @(negedge clk) r1 <= r1 ^ b;
 always_ff @(posedge clk or posedge c1) if (!c1) y0 <= 6; else y0 <= w;
 always @(posedge c1) y1 = y1 + 1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(edge c1) y3 <= y3 + r1 + b;
endmodule
