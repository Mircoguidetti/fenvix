module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic l = 1; wire r = l; always_ff @(posedge clk) o <= a; always @(posedge clk, negedge r) if (!r) l <= 1; else l <= en; assign o2 = l;
endmodule
