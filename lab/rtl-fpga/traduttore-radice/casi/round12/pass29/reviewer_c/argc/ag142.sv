module subag142 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [99:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [99:0] r, output [99:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [5]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [99:0] g(input [99:0] x, input [6:0] p, input [7:0] q); begin g = x[p]; if (q == 1) g = m[p] + q; end endfunction
 function automatic logic [99:0] f(input [99:0] x, input [6:0] p, input [7:0] q); begin f = x[p +: 8]; f = f + g(x, q, q - 1); end endfunction
 wire [6:0] P = d[6:0]; logic [7:0] Q = 8'd5;
 assign y = g(a, Tp, Tq) ^ g(a, P, Q);
 always_ff @(posedge clk) r <= f(r, P, Tq);
endmodule
module ag142(input clk, input c, input [99:0] a, input [15:0] d, output [99:0] r0, y0);
 subag142 #(.TP(0), .TQ(0)) u0(.clk, .c, .a(a), .d, .p(7'd0), .q(d[15:8]), .r(r0), .y(y0));
endmodule
