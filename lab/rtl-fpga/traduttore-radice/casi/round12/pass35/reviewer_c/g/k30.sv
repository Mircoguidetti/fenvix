package p; typedef struct packed {int unsigned W; logic en;} cfg; endpackage
module t import p::*; #(parameter cfg C = '{W: 4, en: 1}) (input clk, input [C.W-1:0] d, input en, output logic [C.W-1:0] y); always_ff @(posedge clk) if (en & C.en) y <= d; endmodule
