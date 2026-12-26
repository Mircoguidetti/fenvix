module subag271 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [99:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [99:0] r, output [99:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [5]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [99:0] g(input signed [99:0] x, input [6:0] p, input signed [7:0] q); begin g = 0; for (int j = 0; j < 2; j++) g = g ^ (x[(p + j) -: 8]); if (q == 3) g = x[p -: 4]; end endfunction
 function automatic logic [99:0] f(input signed [99:0] x, input [6:0] p, input signed [7:0] q); begin f = x[p]; f = f + g(x + 1, 7'd7, 0); end endfunction
 logic [6:0] P; always_comb P = 7'd127; wire [7:0] Q = TQ + 8'(c & ~c);
 assign y = g(r, P, Q) ^ f(a ^ r, Tp, Q);
 always_ff @(posedge clk) if (c) r <= f(a ^ r, P, Tq); else r <= g(a, p, q);
endmodule
module ag271(input clk, input c, input [99:0] a, input [15:0] d, output [99:0] r0, y0, output [99:0] r1, y1);
 subag271 #(.TP(100), .TQ(0)) u0(.clk, .c, .a(a), .d, .p(7'd100), .q(d[15:8]), .r(r0), .y(y0));
 subag271 #(.TP(102), .TQ(0)) u1(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(8'd0), .r(r1), .y(y1));
endmodule
