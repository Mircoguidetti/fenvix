module c521000069(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 13;
 logic [3:0] r1;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r0 = r1 + 3; r0 = 11; r1 = 14; end
 wire [3:0] w = r1 | 4'd3; wire c0 = w[2]; wire c1 = r0[2];
 always @(posedge clk) r0 <= b[0] ? r0 : a;
 always @(negedge clk) r1 <= b[0] ? r1 : a;
 always_ff @(posedge clk or negedge c1) if (!c1) y0 <= 10; else y0 <= r1;
 always @(c0 or c1) y1 = y1 + 1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + r0;
endmodule
