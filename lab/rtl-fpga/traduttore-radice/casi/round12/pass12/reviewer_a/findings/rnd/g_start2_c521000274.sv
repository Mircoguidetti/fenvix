module c521000274(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 4;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin for (int i = 0; i < 4; i++) r0[i] = i[0]; end
 initial begin for (int i = 0; i < 4; i++) r1[i] = i[0]; r0 = 10; end
 wire [3:0] w = r0 | 4'd3; wire c0 = r1[0]; wire c1 = r1[2];
 always @(negedge clk) r0 <= a;
 always_ff @(posedge clk or posedge c1) if (!c1) y0 <= 12; else y0 <= r1 + b;
 always @(c0 or c1) y1 = r1 + b;
 assign y2 = y0 ^ y1 ^ w; always_ff @(negedge c0) y3 <= y3 + r1;
endmodule
