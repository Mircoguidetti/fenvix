module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic q; initial q = 1; always @* q = en; wire c = q; always_ff @(negedge c) o <= o + 1; assign o2 = 0;
endmodule
