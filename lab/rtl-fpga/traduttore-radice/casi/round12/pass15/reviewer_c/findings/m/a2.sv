module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic v [2] = '{1, 1}; always_comb begin v[0] = en; v[1] = f; end wire r = v[1]; always_ff @(posedge clk or negedge r) if (!r) o <= 8'h77; else o <= o + a; assign o2 = 0;
endmodule
