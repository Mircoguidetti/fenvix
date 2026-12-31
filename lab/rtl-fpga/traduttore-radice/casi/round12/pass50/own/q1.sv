// two edges for the standard when both are true
module q1(input logic clk, input logic [3:0] div, output logic a, b); reg s; always_ff @(posedge clk) begin if (div[0]) s <= 1; if (div[1]) s <= 0; end always_ff @(posedge s) a <= div[0]; assign b = s; endmodule
