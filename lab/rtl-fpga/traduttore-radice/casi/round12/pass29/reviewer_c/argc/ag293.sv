module subag293 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [99:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [99:0] r, output [99:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [4]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [99:0] g(input signed [99:0] x, input [6:0] p, input signed [7:0] q); begin g = 0; for (int j = 0; j < 3; j++) g = g ^ ((x >> (p + j)) ^ q); if (q == 1) g = q ** $signed(p); end endfunction
 function automatic logic [99:0] f(input signed [99:0] x, input [6:0] p, input signed [7:0] q); begin f = m[p] + q; f = f + g(x + 1, 7'd21, q); if (q == 2) f = x % q; end endfunction
 wire [6:0] P = TP + 7'(c & ~c); wire [7:0] Q = d[7:0];
 assign y = g(a, P, Tq) ^ g(a ^ r, P, Q);
 always_ff @(posedge clk) r <= f(r, Tp, Q);
endmodule
module ag293(input clk, input c, input [99:0] a, input [15:0] d, output [99:0] r0, y0);
 subag293 #(.TP(1), .TQ(0)) u0(.clk, .c, .a(a), .d, .p(d[2:0]), .q(8'd0), .r(r0), .y(y0));
endmodule
