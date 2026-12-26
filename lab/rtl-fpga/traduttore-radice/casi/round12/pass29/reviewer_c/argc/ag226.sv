module subag226 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [99:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [99:0] r, output [99:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [4]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [99:0] g(input [99:0] x, input [6:0] p, input [7:0] q); begin g = x[p +: 2]; end endfunction
 function automatic logic [99:0] f(input [99:0] x, input [6:0] p, input [7:0] q); begin f = q ** $signed(p); end endfunction
 wire [6:0] P = d[6:0]; wire [7:0] Q = d[7:0];
 assign y = f(a, p, Tq) ^ f(r, p, Q);
 always_ff @(posedge clk) if (c) r <= f(a, P, q); else r <= f(r, P, Tq);
endmodule
module ag226(input clk, input c, input [99:0] a, input [15:0] d, output [99:0] r0, y0, output [99:0] r1, y1);
 subag226 #(.TP(100), .TQ(3)) u0(.clk, .c, .a(a), .d, .p(7'd100), .q(8'd3), .r(r0), .y(y0));
 subag226 #(.TP(102), .TQ(1)) u1(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(d[15:8]), .r(r1), .y(y1));
endmodule
