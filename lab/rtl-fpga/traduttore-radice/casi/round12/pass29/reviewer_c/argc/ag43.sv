module subag43 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [7:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [7:0] r, output [7:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [16]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [7:0] g(input signed [7:0] x, input [6:0] p, input signed [7:0] q); begin g = q ** $signed(p); end endfunction
 function automatic logic [7:0] f(input signed [7:0] x, input [6:0] p, input signed [7:0] q); begin f = q ** $signed(p); f = f + g(x + 1, 7'd79, 8'hff); if (q == 0) f = x[p -: 8]; end endfunction
 wire [6:0] P = TP + 7'(c & ~c); wire [7:0] Q = d[7:0];
 assign y = f(a ^ r, P, Q) ^ f(a, Tp, Tq);
 always_ff @(posedge clk) case (d[1:0]) 0: r <= f(a, P, Tq); 1: r <= f(a ^ r, Tp, Tq); default: r <= a; endcase
endmodule
module ag43(input clk, input c, input [7:0] a, input [15:0] d, output [7:0] r0, y0);
 subag43 #(.TP(1), .TQ(255)) u0(.clk, .c, .a(a), .d, .p(d[2:0]), .q(8'd0), .r(r0), .y(y0));
endmodule
