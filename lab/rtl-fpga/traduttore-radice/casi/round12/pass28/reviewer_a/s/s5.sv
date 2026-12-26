//C clk=2
module sub(input clk, input logic en = 1'b1, input [7:0] a, output logic [7:0] q); assign q = en ? a : 0; endmodule
module s5(input clk, input g, input [7:0] a, output logic [7:0] y); wire r; reg rr; always_ff @(posedge clk) rr <= g; assign r = rr; sub m1(.clk, .en(r), .a, .q(y)); endmodule
