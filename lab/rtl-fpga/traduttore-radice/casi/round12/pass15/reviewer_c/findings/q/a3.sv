module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] l; logic e; logic [7:0] r; always_comb begin e = en; r = l; end always_latch if (!e) l = a; always_ff @(posedge clk) o <= r; assign o2 = 0;
endmodule
