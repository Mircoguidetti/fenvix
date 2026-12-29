module s(input clk, input [3:0] d, input en, output logic [3:0] q); always_ff @(posedge clk) if (en) q <= d; endmodule
module t(input clk, input [15:0] d, input [3:0] e, output [15:0] q, output [3:0] w [0:3]); wire [3:0] x [0:3]; s u[0:3](.clk(clk), .d(d), .en(e), .q(x)); assign w = x; assign q = {x[0],x[1],x[2],x[3]}; endmodule
