module subag81 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [99:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [99:0] r, output [99:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [16]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [99:0] g(input signed [99:0] x, input [6:0] p, input signed [7:0] q); begin g = x[p +: 2]; if (q == 0) g = (x >> p) ^ q; end endfunction
 function automatic logic [99:0] f(input signed [99:0] x, input [6:0] p, input signed [7:0] q); begin f = x / q; f = f + g(x + 1, p + 1, 0); if (q == 1) f = q ** $signed(p); end endfunction
 wire [6:0] P = TP + 7'(c & ~c); logic [7:0] Q = 8'd0;
 assign y = f(a, p, Tq) ^ g(a, P, q);
 always_ff @(posedge clk) r <= f(a, P, Q);
endmodule
module ag81(input clk, input c, input [99:0] a, input [15:0] d, output [99:0] r0, y0, output [99:0] r1, y1, output [99:0] r2, y2);
 subag81 #(.TP(97), .TQ(255)) u0(.clk, .c, .a(a), .d, .p(7'd97), .q(d[15:8]), .r(r0), .y(y0));
 subag81 #(.TP(100), .TQ(1)) u1(.clk, .c, .a(a ^ d), .d, .p(d[6:0]), .q(d[15:8]), .r(r1), .y(y1));
 subag81 #(.TP(0), .TQ(1)) u2(.clk, .c, .a(a ^ d), .d, .p(d[6:0]), .q(8'd1), .r(r2), .y(y2));
endmodule
