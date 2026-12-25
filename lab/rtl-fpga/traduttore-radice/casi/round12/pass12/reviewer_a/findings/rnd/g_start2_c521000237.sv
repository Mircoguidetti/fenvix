module c521000237(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 2;
 logic [3:0] r1 = 2;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = 6; r1 = f(8); r1 = f(12); end
 initial begin r1 = 4; r1 = 1; end
 wire [3:0] w = r1 + r1; wire c0 = w == 3; wire c1 = ~c0;
 always @(negedge clk) r0 <= b[0] ? r0 : a;
 always_ff @(posedge clk or posedge c1) if (c1) y0 <= 1; else y0 <= r0 + b;
 always_latch if (c1) y1 = y1 ^ y1 ^ a;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + a;
endmodule
