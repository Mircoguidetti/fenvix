module t(input clk, input [3:0] a, output logic [3:0] y); logic s; task pulse; s = 1; s = 0; endtask always @(posedge clk) begin if (a[0]) pulse; end always_ff @(posedge s) y <= y + 1; endmodule
