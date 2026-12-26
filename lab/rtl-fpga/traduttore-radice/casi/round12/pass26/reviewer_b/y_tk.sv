//C clk=2
module tk(input clk, input [7:0] a, input v, output logic [7:0] q, output logic [3:0] c, output logic p); task shift(input logic b); q <= {q[6:0], b}; c <= c + 1; endtask task automatic run(); if (v) begin shift(^a); p <= 1; end else p <= 0; endtask always_ff @(posedge clk) begin run(); if (c == 9) c <= 0; end endmodule
