module s1(input clk, input [7:0] a, input signed [3:0] c, input [7:0] b, output [7:0] o); logic [7:0] m [16]; assign o = m[b[3:0]]; always_ff @(posedge clk) m[$signed(a[3:0])] <= b; endmodule
