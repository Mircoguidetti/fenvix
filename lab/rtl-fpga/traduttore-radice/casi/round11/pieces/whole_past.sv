module whole_past(input clk, input [1:0] a, input [3:0] d, output reg [3:0] y, output reg z);
  logic [3:0] m [4]; always_ff @(posedge clk) begin m[a] <= d; y <= $past(m[a]); z <= $sampled(m[2]) == d; end
endmodule
