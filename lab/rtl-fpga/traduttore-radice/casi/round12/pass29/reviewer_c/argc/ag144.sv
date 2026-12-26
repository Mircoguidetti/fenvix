module subag144 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [99:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [99:0] r, output [99:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [8]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function logic [99:0] g(input [99:0] x, input [6:0] p, input [7:0] q); int z; begin g = x / q; if (q == 3) g = q ** $signed(p); end endfunction
 function automatic logic [99:0] f(input [99:0] x, input [6:0] p, input [7:0] q); begin f = $signed(x) / $signed(q); f = f + g(x, q, p); end endfunction
 logic [6:0] P = 7'd127; wire [7:0] Q = TQ + 8'(c & ~c);
 assign y = f(r, p, Q) ^ f(a ^ r, p, Tq);
 always_ff @(posedge clk) r <= f(r, P, q);
endmodule
module ag144(input clk, input c, input [99:0] a, input [15:0] d, output [99:0] r0, y0);
 subag144 #(.TP(99), .TQ(0)) u0(.clk, .c, .a(a), .d, .p(d[2:0]), .q(8'd0), .r(r0), .y(y0));
endmodule
