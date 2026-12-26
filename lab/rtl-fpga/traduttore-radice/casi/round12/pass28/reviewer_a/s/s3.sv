//C clk=2
module sub(input clk, input logic en = 1'b1, input [7:0] a, output logic [7:0] q); assign q = en ? a : 0; endmodule
module s3(input clk, input rst_n, input g, input [7:0] a, output logic [7:0] y); logic r; wire [7:0] t; always_ff @(posedge clk or negedge rst_n) if (!rst_n) r <= 0; else r <= g; sub m1(.clk, .en(r), .a, .q(t)); always_ff @(posedge clk) y <= t; endmodule
