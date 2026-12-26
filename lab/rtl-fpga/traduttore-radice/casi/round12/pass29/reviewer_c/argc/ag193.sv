module subag193 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [99:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [99:0] r, output [99:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [4]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [99:0] g(input [99:0] x, input [6:0] p, input [7:0] q); begin g = m[p] + q; if (q == 1) g = q ** $signed(p); end endfunction
 function logic [99:0] f(input [99:0] x, input [6:0] p, input [7:0] q); int z; begin f = q ** $signed(p); f = f + g(x + 1, p + 1, p); if (q == 1) f = x[p]; end endfunction
 wire [6:0] P = TP + 7'(c & ~c); wire [7:0] Q = TQ;
 assign y = g(a ^ r, P, Q) ^ f(a ^ r, P, Tq);
 always_ff @(posedge clk) if (c) r <= g(r, p, Q); else r <= f(r, P, Q);
endmodule
module ag193(input clk, input c, input [99:0] a, input [15:0] d, output [99:0] r0, y0, output [99:0] r1, y1);
 subag193 #(.TP(100), .TQ(1)) u0(.clk, .c, .a(a), .d, .p(d[6:0]), .q(8'd1), .r(r0), .y(y0));
 subag193 #(.TP(100), .TQ(0)) u1(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(8'd0), .r(r1), .y(y1));
endmodule
