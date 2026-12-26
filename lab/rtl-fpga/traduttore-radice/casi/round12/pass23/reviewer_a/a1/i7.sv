//# i7
module t(input clk, input [7:0] a, output logic [7:0] o);
logic [7:0] c; initial if ($countones(8'h7) == 3) c = 8'h42; else c = 8'h1; logic [7:0] d; initial begin d = 0; repeat (5) d = {d[6:0], ~d[7]}; end
always_ff @(posedge clk) begin c <= c + d; d <= {d[6:0], ^(d & a)}; end assign o = c; endmodule
