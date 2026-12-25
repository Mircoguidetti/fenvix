module c521000114(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 3;
 logic [3:0] r1 = 15;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = f(6); end
 wire [3:0] w = r0 & 4'd3; wire c0 = r1[0]; wire c1 = ~c0;
 always @(posedge clk) r0 <= r0 ^ b;
 always @(posedge clk) r1 <= b[0] ? r1 : a;
 always_ff @(posedge clk or posedge c1) if (!c1) y0 <= 15; else y0 <= r1;
 always_latch if (c1) y1 = y1 ^ y1 ^ r0 + b;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + r1;
endmodule
