module ff #(parameter W = 1, parameter logic [W-1:0] R = '0)(input logic clk, rn, en, input logic [W-1:0] d, output logic [W-1:0] q); always_ff @(posedge clk or negedge rn) if (!rn) q <= R; else if (en) q <= d; endmodule
module q08(input logic clk, rn, input logic [2:0] e, input logic [2:0][3:0] d, output logic [2:0][3:0] q); ff #(.W(4), .R(4'hA)) u[2:0](.clk, .rn, .en(e), .d, .q); endmodule
