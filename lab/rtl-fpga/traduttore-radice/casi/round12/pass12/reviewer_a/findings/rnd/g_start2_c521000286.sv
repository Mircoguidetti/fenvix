module c521000286(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 14;
 logic [3:0] r1 = 3;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = 10; end
 initial begin for (int i = 0; i < 4; i++) r0[i] = i[1]; r1 = r0 + 2; r1 = r1 ^ 1; end
 wire [3:0] w = r1 + r0; wire c0 = w == 9; wire c1 = ~c0;
 always @(posedge clk) r0 <= r0 + 1;
 always_ff @(posedge clk or posedge c1) if (!c1) y0 <= 7; else y0 <= r1 + b;
 always_latch if (c1) y1 = y1 ^ y1 ^ w;
 assign y2 = y0 ^ y1 ^ w; always_ff @(edge c1) y3 <= y3 + a;
endmodule
