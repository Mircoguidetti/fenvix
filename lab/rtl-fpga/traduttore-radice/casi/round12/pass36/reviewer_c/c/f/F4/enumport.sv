package p; typedef enum logic [1:0] {OP_A=2'd1, OP_B=2'd3, OP_C=2'd0} o_e; endpackage
module u(input p::o_e o, input logic [7:0] a, output logic [7:0] y, output p::o_e n); always_comb begin n = o.next(); unique case (o) p::OP_A: y = a; p::OP_B: y = ~a; default: y = 8'(o); endcase end endmodule
module t(input logic clk, input logic [1:0] o, input logic [7:0] a, output logic [7:0] y, output logic [1:0] n); p::o_e q; always_ff @(posedge clk) q <= p::o_e'(o); u i(.o(q), .a, .y, .n); endmodule
