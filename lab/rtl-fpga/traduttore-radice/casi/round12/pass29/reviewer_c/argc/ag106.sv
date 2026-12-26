module subag106 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [99:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [99:0] r, output [99:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [4]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [99:0] g(input [99:0] x, input [6:0] p, input [7:0] q); begin g = q ** $signed(p); end endfunction
 function automatic logic [99:0] f(input [99:0] x, input [6:0] p, input [7:0] q); begin f = 0; for (int j = 0; j < 3; j++) f = f ^ (q ** $signed((p + j))); f = f + g(x + 1, 7'd35, p); if (q == 2) f = q ** $signed(p); end endfunction
 wire [6:0] P = 7'd0; wire [7:0] Q = TQ;
 assign y = f(a ^ r, Tp, q) ^ g(a ^ r, Tp, q);
 always_ff @(posedge clk) r <= g(r, P, Q);
endmodule
module ag106(input clk, input c, input [99:0] a, input [15:0] d, output [99:0] r0, y0, output [99:0] r1, y1, output [99:0] r2, y2);
 subag106 #(.TP(0), .TQ(0)) u0(.clk, .c, .a(a), .d, .p(d[6:0]), .q(8'd0), .r(r0), .y(y0));
 subag106 #(.TP(99), .TQ(0)) u1(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(8'd0), .r(r1), .y(y1));
 subag106 #(.TP(99), .TQ(255)) u2(.clk, .c, .a(a ^ d), .d, .p(d[6:0]), .q(d[15:8]), .r(r2), .y(y2));
endmodule
