module c521000355(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 4;
 logic [3:0] r1 = 14;
 logic [3:0] r2 = 6;
 logic [3:0] r3;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin for (int i = 0; i < 4; i++) r2[i] = i[0]; end
 wire [3:0] w = r2 | 4'd3; wire c0 = |r2; wire c1 = ~c0;
 always @(posedge clk) r0 <= r0 + 1;
 always @(posedge clk) r1 <= a;
 always @(posedge clk) r2 <= r2 + 1;
 always_ff @(negedge c0) y0 <= w;
 always @(posedge c1) y1 = r1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + w;
endmodule
