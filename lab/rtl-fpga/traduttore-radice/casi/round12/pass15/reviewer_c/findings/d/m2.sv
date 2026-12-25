module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [99:0] m; logic [6:0] p; always_comb case (b[2:0]) 0: p = 5; 1: p = 92; 2: p = 93; default: p = 0; endcase always_ff @(posedge clk) if (en) m[p +: 8] <= a; assign o = m[92 +: 8]; assign o2 = m[7:0];
endmodule
