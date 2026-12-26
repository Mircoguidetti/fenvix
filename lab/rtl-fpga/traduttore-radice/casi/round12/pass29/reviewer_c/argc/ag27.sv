module subag27 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [99:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [99:0] r, output [99:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [5]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [99:0] g(input signed [99:0] x, input [6:0] p, input signed [7:0] q); begin g = x[p -: 4]; end endfunction
 function automatic logic [99:0] f(input signed [99:0] x, input [6:0] p, input signed [7:0] q); begin f = 0; for (int j = 0; j < 2; j++) f = f ^ (x % q); end endfunction
 wire [6:0] P = TP; logic [7:0] Q = 8'd100;
 assign y = g(a, 7'd97, Tq) ^ f(a ^ r, 7'd97, Q);
 always_ff @(posedge clk) if (c) r <= f(a, p, Q); else r <= g(a ^ r, P, Q);
endmodule
module ag27(input clk, input c, input [99:0] a, input [15:0] d, output [99:0] r0, y0, output [99:0] r1, y1);
 subag27 #(.TP(97), .TQ(3)) u0(.clk, .c, .a(a), .d, .p(7'd97), .q(d[15:8]), .r(r0), .y(y0));
 subag27 #(.TP(102), .TQ(255)) u1(.clk, .c, .a(a ^ d), .d, .p(7'd102), .q(d[15:8]), .r(r1), .y(y1));
endmodule
