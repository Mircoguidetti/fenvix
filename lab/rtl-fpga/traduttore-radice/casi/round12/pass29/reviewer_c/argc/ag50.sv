module subag50 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [99:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [99:0] r, output [99:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [8]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function logic [99:0] g(input signed [99:0] x, input [6:0] p, input signed [7:0] q); int z; begin g = q ** $signed(p); if (q == 2) g = x % q; end endfunction
 function automatic logic [99:0] f(input signed [99:0] x, input [6:0] p, input signed [7:0] q); begin f = x[p -: 4]; f = f + g(x, q, q - 1); end endfunction
 wire [6:0] P = TP; wire [7:0] Q = d[7:0];
 assign y = f(a, p, Tq) ^ g(a, Tp, Q);
 always_ff @(posedge clk) if (c) r <= g(r, 7'd100, Q); else r <= g(a ^ r, 7'd100, Tq);
endmodule
module ag50(input clk, input c, input [99:0] a, input [15:0] d, output [99:0] r0, y0, output [99:0] r1, y1, output [99:0] r2, y2);
 subag50 #(.TP(100), .TQ(3)) u0(.clk, .c, .a(a), .d, .p(d[2:0]), .q(8'd3), .r(r0), .y(y0));
 subag50 #(.TP(97), .TQ(1)) u1(.clk, .c, .a(a ^ d), .d, .p(7'd97), .q(8'd0), .r(r1), .y(y1));
 subag50 #(.TP(0), .TQ(255)) u2(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(8'd255), .r(r2), .y(y2));
endmodule
