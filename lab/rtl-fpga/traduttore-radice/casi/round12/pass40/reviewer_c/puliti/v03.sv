module v03 (input logic clk, input logic a, output logic [1:0] b); localparam logic [1:0] X = 'x; localparam logic [1:0] K = 2'd1; always_ff @(posedge clk) b <= a ? K : X; endmodule
