module subag148 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [69:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [69:0] r, output [69:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [8]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [69:0] g(input [69:0] x, input [6:0] p, input [7:0] q); begin g = (x >> p) ^ q; if (q == 1) g = q ** $signed(p); end endfunction
 function logic [69:0] f(input [69:0] x, input [6:0] p, input [7:0] q); int z; begin f = m[p] + q; f = f + g(x + 1, p, 8'hff); end endfunction
 wire [6:0] P = TP + 7'(c & ~c); wire [7:0] Q = TQ;
 assign y = g(a ^ r, p, q) ^ f(r, 7'd67, Tq);
 always_ff @(posedge clk) if (c) r <= f(a, P, Q); else r <= g(r, p, Q);
endmodule
module ag148(input clk, input c, input [69:0] a, input [15:0] d, output [69:0] r0, y0, output [69:0] r1, y1);
 subag148 #(.TP(67), .TQ(0)) u0(.clk, .c, .a(a), .d, .p(d[2:0]), .q(8'd0), .r(r0), .y(y0));
 subag148 #(.TP(69), .TQ(1)) u1(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(8'd1), .r(r1), .y(y1));
endmodule
