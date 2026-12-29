module s(input clk, input [3:0] q [0:1] = '{4'd6, 4'd9}, output logic [7:0] y); always @(negedge clk) y <= {q[0], q[1]}; endmodule
module t(input clk, input [3:0] d, output [7:0] o); logic [3:0] w [0:1]; always_ff @(posedge clk) begin w[0] <= d; w[1] <= w[0]; end s u(.clk, .q(w), .y(o)); endmodule
