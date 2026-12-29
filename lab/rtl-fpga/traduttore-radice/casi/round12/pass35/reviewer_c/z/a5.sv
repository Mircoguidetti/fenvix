module t(input clk, input a, output logic [3:0] q); logic p; always @(posedge clk) begin p<=0; if(a) p<=1; end logic [3:0] c; always @(p) c = c + 1; assign q = c; endmodule
