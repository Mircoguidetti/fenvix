module n4(input clk, input [2:0] a, input [71:0] d, output [71:0] y);
 logic [71:0] m [0:7]; logic [71:0] q_0, q; logic [7:0] m_1 [0:7];
 always @(posedge clk) begin m[a] <= d; q <= m[a] + d; m_1[a] <= d[7:0]; end
 always @(posedge clk) begin if (a[0]) q_0 <= q; if (a[1]) q[7:0] <= d[15:8]; end
 always @(posedge clk) begin if (a[2]) m_1[a] <= d[15:8]; if (d[0]) q_0[71:60] <= 0; end
 assign y = q_0 ^ q ^ {9{m_1[a]}};
endmodule
