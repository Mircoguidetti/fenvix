module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] q; logic e; logic [7:0] r; always_comb begin e = en; r = q; end always_ff @(posedge clk or negedge e) if (!e) q <= 0; else q <= a + r; assign o = r; assign o2 = 0;
endmodule
