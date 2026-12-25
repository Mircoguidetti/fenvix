module c520000212(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 6;
 logic [3:0] r1 = 9;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin if (r0[0]) r1 = 12; if (r0[0]) r0 = f(7); end
 initial begin r1 <= 10; if (r0[0]) r0 = 4; end
 initial begin if (r0[1]) r1 = f(14); for (int i = 0; i < 4; i++) r1[i] = i[0]; r1 = f(15); end
 wire [3:0] w = r1 ^ r1; wire c0 = r1 < r1; wire c1 = r0[3];
 always @(negedge clk) r0 <= b[0] ? r0 : a;
 always_ff @(posedge c0) y0 <= r1 + b;
 always @(w) y1 = r0 + b;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + r0;
endmodule
