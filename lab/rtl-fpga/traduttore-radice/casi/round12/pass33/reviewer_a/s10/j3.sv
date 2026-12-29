package p; localparam logic [7:0] K = 8'h3C; logic [7:0] v = 8'd4; endpackage
module t(input clk, input [7:0] a, output logic [7:0] y); initial y = p::K ^ p::v; always_ff @(posedge clk) y <= y + a; endmodule
