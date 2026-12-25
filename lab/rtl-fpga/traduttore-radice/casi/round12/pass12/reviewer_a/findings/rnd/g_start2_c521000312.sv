module c521000312(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 10;
 logic [3:0] r1 = 13;
 logic [3:0] r2;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = f(9); end
 initial begin r1 = 4; r0 = r0 ^ 2; end
 wire [3:0] w = r0 ^ r1; wire c0 = w == 6; wire c1 = ~c0;
 always @(posedge clk) r0 <= b[0] ? r0 : a;
 always_ff @(posedge clk or posedge c1) if (c1) y0 <= 2; else y0 <= w;
 always @(posedge c1) y1 = w ^ y1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(edge c1) y3 <= y3 + w;
endmodule
