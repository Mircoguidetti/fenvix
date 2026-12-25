module c521000188(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 1;
 logic [3:0] r1 = 6;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin for (int i = 0; i < 4; i++) r0[i] = i[1]; r1 = 6; if (r1[1]) r0 = 13; end
 initial begin r0 = 7; r0 = r0 ^ 2; r0 = r1 + 3; end
 initial begin r0 = 13; end
 wire [3:0] w = r1 + a; wire c0 = w == 7; wire c1 = ~c0;
 always @(posedge clk) r0 <= r0 + 1;
 always_ff @(posedge clk or posedge c1) if (c1) y0 <= 14; else y0 <= r1;
 always @(posedge c1) y1 = w ^ y1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge clk) y3 <= y3 + r0 + b;
endmodule
