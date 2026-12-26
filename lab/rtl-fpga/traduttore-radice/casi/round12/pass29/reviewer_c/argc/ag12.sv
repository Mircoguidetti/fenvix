module subag12 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [99:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [99:0] r, output [99:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [5]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [99:0] g(input signed [99:0] x, input [6:0] p, input signed [7:0] q); begin g = x / q; if (q == 2) g = q ** $signed(p); end endfunction
 function automatic logic [99:0] f(input signed [99:0] x, input [6:0] p, input signed [7:0] q); begin f = x % q; f = f + g(x, q, p); end endfunction
 wire [6:0] P = 7'd0; wire [7:0] Q = 8'd127;
 assign y = f(a, p, q) ^ f(a ^ r, p, Q);
 always_ff @(posedge clk) if (c) r <= f(a ^ r, P, Q); else r <= g(a ^ r, p, q);
endmodule
module ag12(input clk, input c, input [99:0] a, input [15:0] d, output [99:0] r0, y0, output [99:0] r1, y1, output [99:0] r2, y2);
 subag12 #(.TP(1), .TQ(0)) u0(.clk, .c, .a(a), .d, .p(d[6:0]), .q(8'd0), .r(r0), .y(y0));
 subag12 #(.TP(0), .TQ(0)) u1(.clk, .c, .a(a ^ d), .d, .p(d[6:0]), .q(8'd0), .r(r1), .y(y1));
 subag12 #(.TP(102), .TQ(3)) u2(.clk, .c, .a(a ^ d), .d, .p(d[6:0]), .q(8'd3), .r(r2), .y(y2));
endmodule
