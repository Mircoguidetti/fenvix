module dv4(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
reg [7:0] m [0:3]; always @(posedge clk) begin m[d[1:0]] <= e; q <= m[i[1:0]] / m[i[1:0]] + {8'd0, d} / {8'd0, d} + (d >= 8'd128 ? d : d) / d; end
endmodule
