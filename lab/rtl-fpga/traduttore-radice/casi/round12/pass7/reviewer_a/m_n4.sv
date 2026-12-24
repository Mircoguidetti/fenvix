module t(input clk, input [7:0] a, b, input s, u, output logic [7:0] y);
 logic [7:0] m [2];
 always_ff @(posedge clk) m[0] <= a;
 always_ff @(posedge clk) m[1] = m[0] + b;
 assign y = m[1];
endmodule
