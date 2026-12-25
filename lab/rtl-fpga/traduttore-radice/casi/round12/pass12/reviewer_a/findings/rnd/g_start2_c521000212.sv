module c521000212(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r0 = f(4); end
 initial begin r0 = f(8); end
 wire [3:0] w = r1 ^ r1; wire c0 = w[1]; wire c1 = ~c0;
 always @(posedge clk) r0 <= b[0] ? r0 : a;
 always @(negedge clk) r1 <= a;
 always_ff @(posedge c0) y0 <= r0 + b;
 always @(c0) y1 = a;
 assign y2 = y0 ^ y1 ^ w; always_ff @(negedge c0) y3 <= y3 + w;
endmodule
