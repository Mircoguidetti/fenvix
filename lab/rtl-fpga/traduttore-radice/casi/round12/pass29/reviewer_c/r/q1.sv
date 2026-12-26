module q1(input clk, input sw, input we, input [9:0] a, input [7:0] d, output logic [7:0] q);
 logic [7:0] m [2][1024] = '{default:'0};
 always_ff @(posedge clk) begin if (we) m[0][a] <= d; if (sw) m[1] <= m[0]; q <= m[1][a]; end
endmodule
