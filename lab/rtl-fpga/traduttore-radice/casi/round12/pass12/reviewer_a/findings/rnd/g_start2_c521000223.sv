module c521000223(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 9;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r0 = r1 + 3; r1 = f(10); for (int i = 0; i < 4; i++) r1[i] = i[0]; end
 wire [3:0] w = r0 + r1; wire c0 = r0 < r1; wire c1 = ~c0;
 always @(posedge clk) r0 <= b[0] ? r0 : a;
 always_ff @(posedge clk or posedge c1) if (!c1) y0 <= 11; else y0 <= r0 + b;
 always @(c0) y1 = y1 + 1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + w;
endmodule
