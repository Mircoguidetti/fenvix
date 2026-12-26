module q2(input clk, input sw, input we, input [9:0] a, input [7:0] d, output logic [7:0] q);
 logic [7:0] m0 [1024] = '{default:'0}; logic [7:0] m1 [1024] = '{default:'0};
 always_ff @(posedge clk) begin if (we) m0[a] <= d; if (sw) m1 <= m0; q <= m1[a]; end
endmodule
