module subag283 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [7:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [7:0] r, output [7:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [4]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function logic [7:0] g(input [7:0] x, input [6:0] p, input [7:0] q); int z; begin g = q ** $signed(p); end endfunction
 function automatic logic [7:0] f(input [7:0] x, input [6:0] p, input [7:0] q); begin f = x % q; f = f + g(x, 7'd62, 8'hff); end endfunction
 logic [6:0] P; always_comb P = 7'd0; wire [7:0] Q = d[7:0];
 assign y = f(r, P, Q) ^ f(r, P, Q);
 always_ff @(posedge clk) case (d[1:0]) 0: r <= g(a, Tp, Tq); 1: r <= f(a ^ r, 7'd1, Q); default: r <= a; endcase
endmodule
module ag283(input clk, input c, input [7:0] a, input [15:0] d, output [7:0] r0, y0, output [7:0] r1, y1);
 subag283 #(.TP(1), .TQ(255)) u0(.clk, .c, .a(a), .d, .p(d[6:0]), .q(8'd255), .r(r0), .y(y0));
 subag283 #(.TP(7), .TQ(0)) u1(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(8'd0), .r(r1), .y(y1));
endmodule
