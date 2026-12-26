module subag175 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [99:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [99:0] r, output [99:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [8]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [99:0] g(input [99:0] x, input [6:0] p, input [7:0] q); begin g = 0; for (int j = 0; j < 3; j++) g = g ^ (x[(p + j) -: 8]); end endfunction
 function automatic logic [99:0] f(input [99:0] x, input [6:0] p, input [7:0] q); begin f = x[p]; end endfunction
 wire [6:0] P = d[6:0]; wire [7:0] Q = TQ + 8'(c & ~c);
 assign y = g(a, 7'd100, Q) ^ f(a ^ r, Tp, Q);
 always_ff @(posedge clk) r <= f(a ^ r, P, Tq);
endmodule
module ag175(input clk, input c, input [99:0] a, input [15:0] d, output [99:0] r0, y0);
 subag175 #(.TP(100), .TQ(3)) u0(.clk, .c, .a(a), .d, .p(7'd100), .q(8'd3), .r(r0), .y(y0));
endmodule
