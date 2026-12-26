module subag133 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [99:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [99:0] r, output [99:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [4]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [99:0] g(input signed [99:0] x, input [6:0] p, input signed [7:0] q); begin g = (x >> p) ^ q; end endfunction
 function automatic logic [99:0] f(input signed [99:0] x, input [6:0] p, input signed [7:0] q); begin f = x[p]; f = f + g(x + 1, 7'd64, p); if (q == 1) f = x[p +: 8]; end endfunction
 logic [6:0] P = 7'd5; wire [7:0] Q = 8'd5;
 assign y = g(r, P, Q) ^ g(r, P, Q);
 always_ff @(posedge clk) if (c) r <= g(a ^ r, Tp, q); else r <= f(a ^ r, p, q);
endmodule
module ag133(input clk, input c, input [99:0] a, input [15:0] d, output [99:0] r0, y0, output [99:0] r1, y1);
 subag133 #(.TP(99), .TQ(1)) u0(.clk, .c, .a(a), .d, .p(d[6:0]), .q(d[15:8]), .r(r0), .y(y0));
 subag133 #(.TP(97), .TQ(0)) u1(.clk, .c, .a(a ^ d), .d, .p(d[6:0]), .q(8'd0), .r(r1), .y(y1));
endmodule
